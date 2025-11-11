#!/bin/bash

# CONFIGURATION
EC2_IP="44.214.44.221"
KEY_PATH=~/.ssh/ebill-key
#BIN_SRC="$HOME/Downloads/sample-bin-files"
BIN_SRC="/mnt/c/Users/Owner/Downloads/sample-bin-files"
EFS_ID="fs-08f16d565cb79e5f3"

echo "📤 Copying .bin files to EC2..."
scp -i "$KEY_PATH" "$BIN_SRC"/*.bin ec2-user@$EC2_IP:/home/ec2-user/

echo "🔧 Mounting EFS and moving .bin files..."
ssh -i "$KEY_PATH" ec2-user@$EC2_IP << EOF
  sudo yum install -y amazon-efs-utils
  sudo mkdir -p /mnt/efs
  sudo mount -t efs $EFS_ID:/ /mnt/efs
  sudo cp /home/ec2-user/*.bin /mnt/efs/
  ls -lh /mnt/efs/
  echo '✅ .bin files copied to /mnt/efs'
EOF
