import os
import boto3
import datetime as dt

cw = boto3.client('cloudwatch')

def arn_to_dim(arn: str) -> str:
    resource = arn.split(':', 5)[5]
    parts = resource.split('/')
    return '/'.join(parts[1:])

def lambda_handler(event, context):
    alb_arn = os.environ['ALB_ARN']
    tg_arn  = os.environ['TG_ARN']
    namespace = os.environ.get('METRIC_NAMESPACE', 'Custom/ECSAutoscaling')
    metric    = os.environ.get('METRIC_NAME', 'fetch.autoscale.metric')

    end = dt.datetime.utcnow()
    start = end - dt.timedelta(minutes=1)

    dims = [
        {'Name': 'LoadBalancer', 'Value': arn_to_dim(alb_arn)},
        {'Name': 'TargetGroup',  'Value': arn_to_dim(tg_arn)},
    ]

    stats = cw.get_metric_statistics(
        Namespace='AWS/ApplicationELB',
        MetricName='RequestCount',
        Dimensions=dims,
        StartTime=start,
        EndTime=end,
        Period=60,
        Statistics=['Sum']
    )

    reqs_per_min = 0.0
    dps = stats.get('Datapoints', [])
    if dps:
        reqs_per_min = sorted(dps, key=lambda x: x['Timestamp'])[-1]['Sum']

    cw.put_metric_data(
        Namespace=namespace,
        MetricData=[{
            'MetricName': metric,
            'Value': reqs_per_min,
            'Unit': 'Count'
        }]
    )

    return {'requests_per_minute': reqs_per_min}
