# PowerShell script to SCP .bin files to EC2 and SSH to mount EFS

# --- 🔧 CONFIGURATION ---
$EC2_IP = "44.214.44.221"                              # from terraform output
$KEY_PATH = "$env:USERPROFILE\.ssh\ebill-key"        # private key path
$BIN_SRC = "C:/Users/Owner/Downloads/sample-bin-files" # forward slashes to avoid ':' conflict
$EFS_ID = "fs-08f16d565cb79e5f3"                        # from terraform output

# --- 🟡 COPY .bin FILES TO EC2 ---
Write-Output "📤 Copying .bin files to EC2..."
$sourceFiles = Join-Path $BIN_SRC "*.bin"
scp -i $KEY_PATH $sourceFiles "ec2-user@$EC2_IP:'/home/ec2-user/'"


# --- 🟢 SSH INTO EC2 AND MOUNT EFS ---
Write-Output "🔧 Mounting EFS and moving .bin files..."

$mountCommands = @"
sudo yum install -y amazon-efs-utils
sudo mkdir -p /mnt/efs
sudo mount -t efs ${EFS_ID}:/ /mnt/efs
sudo cp /home/ec2-user/*.bin /mnt/efs/
ls -lh /mnt/efs/
echo '✅ .bin files copied to /mnt/efs'
"@

ssh -i $KEY_PATH ec2-user@$EC2_IP $mountCommands
