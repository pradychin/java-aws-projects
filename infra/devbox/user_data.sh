#!/bin/bash
yum update -y
yum install -y git
amazon-linux-extras install docker -y
service docker start
usermod -aG docker ec2-user

# === Dev user 1 ===
useradd -m devuser1
mkdir -p /home/devuser1/.ssh
echo "ssh-rsa AAAAB3NzaC1yc2EAAAADAQABAAACAQC4/vF8PB/GjxTnPgyJ99yL1etXLc2NpL6OMx6GN7/658tBorQIntqf1Uzkw0iEuXJ2F8k1fsHaUaziGlaZFjUTExv9Fj6+iyPpkPC2RWd+BSW/swfEPGTSRfx/LEnD79aoENZkrlbVl4Oeek39vARTyF8iui1Eb2PtclI2UGSVHw92udW6iUBQPuYuHt+U4HkRZvuDa/VCPh09Wf7eOUM3iDi62V3YPbgjSStbRFwPWjDkxSPMFZXu9Z5ZEzhhaU6hQrM3s8BY9WHvN50Q5GAZESmD+B8I7lbmUvrUTcEgOBhTnfPZOHM5hIOqUbDJ/WRvlwczF+diETYbC43Qxes3Gk44AMVGndqd0Yli4r/YhsKhwuQfp1tznS7wvhTxkCfMrEYP5HvFB2q4UGNJd10RKygEcjav8VbnedF1SmHzuBqgH+dpNz502tZifd/AsLeUOY++OcMOgkivlsxjRXmEEG3AcwzlWKAxOYWsxHSyyCTtswQaHjXZ9Zo9fEHg1l9vxlHR1Yf9oKbVzlIdphdfRdbLn9BvvWQgqzZGZYLvXPX1o1qIBeEJLt4BwkEGbrgBjcwtGGTCFpic3XgEs8AycDU3oBWNih6ylnZ9O1CNdcfxqwolER8FmqHDin6e5mbtfMG3NpBEmHyO0dQejzvUE4YQhoSsYiXyngipvsUUTQ== sireesha.beeram@gmail.com" > /home/devuser1/.ssh/authorized_keys
chown -R devuser1:devuser1 /home/devuser1/.ssh
chmod 700 /home/devuser1/.ssh
chmod 600 /home/devuser1/.ssh/authorized_keys
usermod -aG docker devuser1

# === Dev user 2 ===
useradd -m devuser2
mkdir -p /home/devuser2/.ssh
echo "ssh-rsa AAAAB3... devuser2@laptopssh-rsa AAAAB3NzaC1yc2EAAAADAQABAAACAQC4/vF8PB/GjxTnPgyJ99yL1etXLc2NpL6OMx6GN7/658tBorQIntqf1Uzkw0iEuXJ2F8k1fsHaUaziGlaZFjUTExv9Fj6+iyPpkPC2RWd+BSW/swfEPGTSRfx/LEnD79aoENZkrlbVl4Oeek39vARTyF8iui1Eb2PtclI2UGSVHw92udW6iUBQPuYuHt+U4HkRZvuDa/VCPh09Wf7eOUM3iDi62V3YPbgjSStbRFwPWjDkxSPMFZXu9Z5ZEzhhaU6hQrM3s8BY9WHvN50Q5GAZESmD+B8I7lbmUvrUTcEgOBhTnfPZOHM5hIOqUbDJ/WRvlwczF+diETYbC43Qxes3Gk44AMVGndqd0Yli4r/YhsKhwuQfp1tznS7wvhTxkCfMrEYP5HvFB2q4UGNJd10RKygEcjav8VbnedF1SmHzuBqgH+dpNz502tZifd/AsLeUOY++OcMOgkivlsxjRXmEEG3AcwzlWKAxOYWsxHSyyCTtswQaHjXZ9Zo9fEHg1l9vxlHR1Yf9oKbVzlIdphdfRdbLn9BvvWQgqzZGZYLvXPX1o1qIBeEJLt4BwkEGbrgBjcwtGGTCFpic3XgEs8AycDU3oBWNih6ylnZ9O1CNdcfxqwolER8FmqHDin6e5mbtfMG3NpBEmHyO0dQejzvUE4YQhoSsYiXyngipvsUUTQ== sireesha.beeram@gmail.com" > /home/devuser2/.ssh/authorized_keys
chown -R devuser2:devuser2 /home/devuser2/.ssh
chmod 700 /home/devuser2/.ssh
chmod 600 /home/devuser2/.ssh/authorized_keys
usermod -aG docker devuser2
