# PowerShell script to destroy all Terraform-managed infrastructure and capture output

# Navigate to the terraform directory (edit path if needed)
Set-Location -Path "$(Split-Path -Parent $MyInvocation.MyCommand.Definition)"

# Initialize Terraform (if not already initialized)
terraform init

# Run terraform destroy and capture all output (including errors)
terraform destroy -auto-approve *>&1 | Tee-Object -FilePath destroy_output.txt

Write-Host "Terraform destroy complete. Output saved to destroy_output.txt."
