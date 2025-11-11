# PowerShell script to plan and apply Terraform, saving all output and errors

# 1. Initialize Terraform
echo "Initializing Terraform..."
terraform init *>&1 | Tee-Object -FilePath init_output.txt

# 2. Create a plan and save it to a file
echo "Planning Terraform changes..."
terraform plan -out=tfplan *>&1 | Tee-Object -FilePath plan_output.txt

# 3. Show the plan in human-readable format
echo "Saving human-readable plan..."
terraform show -no-color tfplan > plan_human_readable.txt

# 4. Apply the plan and save the output (including errors)
echo "Applying Terraform plan..."
terraform apply -auto-approve tfplan *>&1 | Tee-Object -FilePath apply_output.txt

# 5. Save the Terraform outputs (resource IDs, etc.) to a file
echo "Saving Terraform outputs..."
terraform output > resource_ids.txt

echo "All steps complete. Check the output files for details."
