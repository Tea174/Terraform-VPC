# Terraform VPC
 *Practice Terraform fundamentals by simulating AWS VPC infrastructure locally (no cloud costs)*

📋 What I built is **a simulated VPC network with:**

- 1 VPC with configurable CIDR block
- 2 Public Subnets (internet-accessible)
- 2 Private Subnets (isolated)
- Internet Gateway
- NAT Gateway
- Route Tables with proper associations

=> Output: JSON files representing the infrastructure configuration 

### Run the workflow

- Initialize (download providers):
  **terraform init**

- Preview changes
  **terraform plan**

- Create infrastructure
  **terraform apply**
- Type **'yes'** when prompted
- View results
  **terraform output** <br>
  **cat output/INFRASTRUCTURE_SUMMARY.txt**
- Clean up
  **terraform destroy**


## 📁 Project Structure
```
terraform-vpc-exercise/
├── main.tf              # Infrastructure resources
├── variables.tf         # Configurable inputs
├── outputs.tf           # Results to display
├── terraform.tfvars     # Custom values (optional)
├── .terraform/          # Provider plugins (auto-created)
├── terraform.tfstate    # State file (auto-created)
└── output/              # Generated JSON files (auto-created)
    ├── vpc.json
    ├── public_subnet_1.json
    ├── public_subnet_2.json
    ├── private_subnet_1.json
    ├── private_subnet_2.json
    ├── internet_gateway.json
    ├── nat_gateway.json
    ├── public_route_table.json
    ├── private_route_table.json
    └── INFRASTRUCTURE_SUMMARY.txt
```