# Devbox EC2 Setup with GitHub Access (AWS Free Tier)

This guide walks you through provisioning a developer EC2 instance ("devbox") on AWS using Terraform, configuring GitHub access via HTTPS + PAT (Personal Access Token), and safely tearing it down to avoid charges.

---

## ✅ Prerequisites

- AWS account (Free Tier eligible)
- GitHub account
- GitHub [Personal Access Token (PAT)](https://github.com/settings/tokens)
- Terraform installed
- SSH key pair created (via `ssh-keygen`)
- Public key added to Terraform config

---

## 🚀 Setup Steps

### 1. Clone or Create Terraform Project Structure

```
infra/
└── devbox/
    ├── main.tf
    ├── variables.tf
    ├── outputs.tf
    └── user_data.sh
```

### 2. Generate an SSH Key Pair (if not already)

```bash
ssh-keygen -t rsa -b 4096 -C "your_email@example.com"
```

Use the `.pub` file in your Terraform `public_key_path`.

---

### 3. Create a GitHub PAT (HTTPS Access)

- Go to [https://github.com/settings/tokens](https://github.com/settings/tokens)
- Generate a **fine-grained token**
- Scope: `repo` (for private repos)
- Copy the token (you'll need it during `git clone`)

---

### 4. Configure Terraform

Update `variables.tf` with:

- Your region
- Key name
- Path to your public SSH key
- Allowed CIDR (e.g., your public IP)

---

### 5. Provision Devbox

From `infra/devbox`:

```bash
terraform init
terraform apply
```

Confirm the plan and wait for the instance to be created.

---

### 6. SSH into Devbox as Developer User

```bash
ssh -i ~/.ssh/id_rsa devuser1@<public-ip>
```

---

### 7. Install Git (Manual, or via user_data)

```bash
sudo yum install -y git
```

---

### 8. Configure Git and Pull Code

```bash
git config --global user.name "Your Name"
git config --global user.email "your_email@example.com"
git config --global credential.helper store
git clone https://github.com/<your-username>/<your-repo>.git
```

When prompted, use:
- **Username**: GitHub username
- **Password**: Your GitHub PAT

This stores credentials in `~/.git-credentials` for future access.

---

## 🧹 Teardown (Destroy to Save Costs)

To destroy all resources:

```bash
terraform destroy
```

This will:
- Terminate the EC2 instance
- Remove security groups, internet gateway, etc.

✅ Check in AWS Console to verify:
- EC2 is terminated
- EBS volumes are deleted
- IGW is detached and gone

---

## 💡 Notes

- All provisioning is idempotent via Terraform
- Credentials are stored per user (`~/.git-credentials`)
- `user_data.sh` can automate Docker/Git/user setup
- Terraform-managed IGW and route are imported into state (if manual fix was needed)

---

## 📌 Optional Improvements

- Automate repo cloning on first login
- Inject PAT securely via secrets manager or encrypted env files
- Convert to module for reuse across projects

---

## ✅ You've Learned How To

- Use PAT + Git on EC2 securely
- Manage multi-user EC2 access with SSH keys
- Use Terraform to provision and destroy infra