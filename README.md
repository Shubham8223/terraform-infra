# Infrastructure as Code - Complete Guide

This repository contains a complete Terraform infrastructure setup with reusable base modules published to Terraform Cloud Private Registry and application-specific configurations.

## 📋 Table of Contents

1. [Quick Start](#quick-start)
2. [Repository Structure](#repository-structure)
3. [Architecture Overview](#architecture-overview)
4. [Module Flow & Dependencies](#module-flow--dependencies)
5. [Terraform Cloud Setup](#terraform-cloud-setup)
6. [Module Publishing](#module-publishing)
7. [Using Modules](#using-modules)
8. [Application Deployment](#application-deployment)
9. [Backend Infrastructure](#backend-infrastructure)
10. [User Data Architecture](#user-data-architecture)
11. [Security Best Practices](#security-best-practices)
12. [Troubleshooting](#troubleshooting)

---

## Quick Start

### Prerequisites

```bash
# Required tools
aws --version          # AWS CLI configured
terraform --version    # Terraform >= 1.0
git --version          # Version control
```

### Deploy Your First Application

```bash
# 1. Navigate to application directory
cd apps/app1/dev

# 2. Copy and configure variables
cp terraform.tfvars.example terraform.tfvars
# Edit terraform.tfvars with your values (NEVER commit this file!)

# 3. Initialize Terraform
terraform init

# 4. Review deployment plan
terraform plan

# 5. Apply configuration
terraform apply
```

---

## Repository Structure

```
your-infrastructure/
├── modules/
│   └── base/                    # Reusable base modules
│       ├── vpc/                 # VPC, subnets, routing
│       ├── ec2/                 # EC2 instances, security groups
│       ├── route53/             # DNS management
│       ├── cloudwatch/          # Monitoring and alarms
│       ├── storage/             # S3, DynamoDB, KMS (example)
│       ├── lambda/              # Lambda functions (example)
│       ├── lambda-layers/       # Lambda layers (example)
│       ├── api-gateway/         # API Gateway (example)
│       ├── kinesis/             # Kinesis streams (example)
│       ├── cognito/             # Cognito pools (example)
│       └── s3-lambda-permissions/ # S3 event permissions
├── apps/                        # Application-specific configurations
│   └── app1/
│       ├── dev/                 # Development environment
│       │   ├── main.tf
│       │   ├── variables.tf
│       │   ├── outputs.tf
│       │   ├── terraform.tfvars.example
│       │   └── backend_infrastructure.tf
│       └── prod/                # Production environment
│           ├── main.tf
│           ├── variables.tf
│           ├── outputs.tf
│           └── terraform.tfvars.example
├── README.md                    # This file
└── IMPLEMENTATION_GUIDE.md      # Complete end-to-end guide
```

---

## Architecture Overview

### Module Flow

```
┌─────────────────────────────────────────────┐
│     Application Layer (apps/app1/)          │
│  ┌─────────────────────────────────────┐    │
│  │  main.tf                            │    │
│  │  - Calls modules from Registry      │    │
│  │  - Configures app-specific resources│    │
│  └──────────────┬──────────────────────┘    │
└─────────────────┼───────────────────────────┘
                  │
                  │ Uses modules from
                  │ Terraform Cloud Registry
                  │
┌─────────────────▼────────────────────────────┐
│   Terraform Cloud Private Registry           │
│  app.terraform.io/YourOrg/vpc/aws            │
│  app.terraform.io/YourOrg/ec2/aws            │
│  app.terraform.io/YourOrg/route53/aws        │
│  app.terraform.io/YourOrg/storage/aws        │
│  app.terraform.io/YourOrg/lambda/aws         │
└─────────────────┬────────────────────────────┘
                  │
                  │ Published from Git tags
                  │
┌─────────────────▼────────────────────────────┐
│      Base Modules (modules/base/)            │
│  - vpc/                                      │
│  - ec2/                                      │
│  - route53/                                  │
│  - storage/                                  │
│  - lambda/                                   │
└─────────────────┬────────────────────────────┘
                  │
                  │ Creates AWS resources
                  │
┌─────────────────▼───────────────────────────┐
│           AWS Resources                     │
│  - VPC, Subnets, IGW                        │
│  - EC2 Instances                            │
│  - S3, DynamoDB                             │
│  - Lambda Functions                         │
│  - API Gateway                              │
└─────────────────────────────────────────────┘
```

---

## Module Flow & Dependencies

### Module Dependency Chain

```
Application (apps/app1/dev/main.tf)
  ├──> VPC Module
  │      └──> Creates: VPC, Subnets, IGW, NAT Gateway
  │      └──> Outputs: vpc_id, public_subnet_ids, private_subnet_ids
  │
  ├──> EC2 Module (depends_on: VPC)
  │      └──> Creates: Security Groups, EC2 Instances, EIPs, CloudWatch Alarms
  │      └──> Uses: VPC outputs (vpc_id, public_subnet_ids)
  │      └──> Outputs: instance_public_ips, instance_private_ips
  │
  └──> Route53 Module (depends_on: EC2)
         └──> Creates: DNS Records
         └──> Uses: EC2 outputs (instance_public_ips)
```

### Variable Passing Flow

```
App Variables (apps/app1/dev/variables.tf)
  ↓
App Main (apps/app1/dev/main.tf)
  ↓ (templatefile for scripts)
App User Data Script (apps/app1/dev/user_data/app1_specific.sh)
  ↓
EC2 Module (modules/base/ec2/main.tf)
  ↓ (embeds in hybrid_user_data.sh)
Base User Data Scripts (modules/base/ec2/user_data/)
  ↓
EC2 Instance (user_data execution on boot)
```

### VPC Module Flow

**App calls VPC Module:**

```hcl
module "vpc" {
  source = "app.terraform.io/YourOrg/vpc/aws"
  version = "1.0.1"

  project_name         = var.project_name
  environment          = var.environment
  vpc_cidr            = var.vpc_cidr
  availability_zones   = var.availability_zones
  use_existing_vpc    = var.use_existing_vpc
  existing_vpc_id     = var.existing_vpc_id
  existing_vpc_name   = var.existing_vpc_name
}
```

**VPC Module Logic:**

1. If `use_existing_vpc = true`:
   - If `existing_vpc_id` provided → Use it directly
   - Else if `existing_vpc_name` provided → Lookup by Name tag
2. If `use_existing_vpc = false`:
   - Create new VPC with specified CIDR
   - Create public/private subnets
   - Create Internet Gateway
   - Optionally create NAT Gateway

### EC2 Module Flow

**App calls EC2 Module:**

```hcl
module "ec2" {
  source = "app.terraform.io/YourOrg/ec2/aws"
  version = "1.0.1"

  project_name      = var.project_name
  environment       = var.environment
  vpc_id           = module.vpc.vpc_id
  public_subnet_ids = module.vpc.public_subnet_ids
  key_pair_name    = var.key_pair_name

  instance_count   = var.instance_count
  instance_type    = var.instance_type
  volume_size      = var.volume_size

  use_hybrid_user_data = true
  app_specific_script_content = templatefile("${path.module}/user_data/app1_specific.sh", {
    project_name  = var.project_name
    environment   = var.environment
  })
}
```

**EC2 Module Logic:**

1. **Create Security Group:**

   - Unified security group with ports for all services
   - SSH (22), HTTP (80), HTTPS (443)
   - API (9006), Health (9090)

2. **Create EC2 Instances:**

   - Creates `instance_count` number of instances
   - Each instance gets user data script that installs:
     - Base services (Docker, Nginx, AWS CLI)
     - App-specific configuration from app's user data script

3. **Create Elastic IPs:**

   - One EIP per instance
   - Optionally reuse existing unassociated EIPs

4. **Create CloudWatch Alarms:**
   - CPU, Network, Disk, Memory alarms for each instance

---

## Terraform Cloud Setup

### Step 1: Create Organization

1. Go to [https://app.terraform.io](https://app.terraform.io)
2. Sign up and create an organization (e.g., "YourOrg")

### Step 2: Configure AWS Credentials

```bash
# Create IAM user for Terraform Cloud
aws iam create-user --user-name terraform-cloud

# Attach AdministratorAccess policy
aws iam attach-user-policy \
  --user-name terraform-cloud \
  --policy-arn arn:aws:iam::aws:policy/AdministratorAccess

# Create access key
aws iam create-access-key --user-name terraform-cloud
```

Save the Access Key ID and Secret Access Key securely.

### Step 3: Connect Git Repository

1. In Terraform Cloud, go to **Settings** → **Version Control**
2. Connect your Git provider (GitHub, GitLab, etc.)
3. Authorize Terraform Cloud access

---

## Module Publishing

### Step 1: Create Git Tags

Terraform Cloud Registry uses Git tags for versioning:

```bash
# Navigate to repository root
cd /path/to/your-infrastructure

# Create tags for each module (format: [module-name]-v[version])
git tag vpc-v1.0.1
git tag ec2-v1.0.1
git tag route53-v1.0.1
git tag cloudwatch-v1.0.1
git tag storage-v1.0.1
git tag lambda-v1.0.1
git tag lambda-layers-v1.0.1
git tag api-gateway-v1.0.1
git tag kinesis-v1.0.1
git tag cognito-v1.0.1

# Push tags to repository
git push origin --tags
```

### Step 2: Publish to Registry

1. **Login to Terraform Cloud**

   - Go to [https://app.terraform.io](https://app.terraform.io)
   - Select your organization

2. **Navigate to Registry**

   - Go to **Registry** → **Private** → **Publish Module**

3. **Publish Each Module**

   - Select your Git provider
   - Choose repository
   - Select module path: `modules/base/[module-name]`
   - Terraform Cloud detects version from Git tag
   - Click **"Publish Module"**

4. **Verify Publishing**
   - Check **Registry** → **Private**
   - All modules should show version `1.0.1`

### Module Structure Requirements

Each module must have:

- ✅ `terraform.tf` - Version constraints and providers
- ✅ `main.tf` - Core resource definitions
- ✅ `variables.tf` - Input variables with descriptions
- ✅ `outputs.tf` - Output values with descriptions
- ✅ `README.md` - Module documentation (optional but recommended)

---

## Using Modules

### Module Source Format

```
app.terraform.io/[organization]/[module-name]/[provider]
```

### Example: VPC Module

```hcl
module "vpc" {
  source = "app.terraform.io/YourOrg/vpc/aws"
  version = "1.0.1"

  project_name         = "app1"
  environment          = "dev"
  vpc_cidr            = "10.0.0.0/16"
  availability_zones   = ["us-east-2a", "us-east-2b"]
  public_subnet_cidrs  = ["10.0.1.0/24", "10.0.2.0/24"]
  private_subnet_cidrs = ["10.0.10.0/24", "10.0.20.0/24"]
  enable_nat_gateway   = false
}
```

### Example: EC2 Module

```hcl
module "ec2" {
  source = "app.terraform.io/YourOrg/ec2/aws"
  version = "1.0.1"

  project_name      = "app1"
  environment       = "dev"
  vpc_id           = module.vpc.vpc_id
  public_subnet_ids = module.vpc.public_subnet_ids
  key_pair_name    = "app1-dev-key"

  instance_count   = 1
  instance_type    = "t2.micro"
  volume_size      = 8

  use_hybrid_user_data = true
  app_specific_script_content = templatefile("${path.module}/user_data/app1_specific.sh", {
    project_name  = "app1"
    environment   = "dev"
  })
}
```

### Example: Route53 Module

```hcl
module "route53" {
  source = "app.terraform.io/YourOrg/route53/aws"
  version = "1.0.1"

  count = var.domain_name != "" ? 1 : 0

  project_name = "app1"
  environment  = "dev"
  domain_name  = "example.com"

  create_main_record = true

  main_domain_ip = module.ec2.instance_public_ips[0]
}
```

---

## Application Deployment

### Step 1: Configure Workspace

1. **Create Workspace in Terraform Cloud**

   - Name: `app1-dev`
   - Working Directory: `apps/app1/dev`
   - Terraform Version: `1.0.0` or higher

2. **Configure Variables**

   - Go to **Variables** tab
   - Add required variables:
     - `aws_region = "us-east-2"`
     - `project_name = "app1"`
     - `environment = "dev"`
     - `key_pair_name = "app1-dev-key"`

3. **Configure Environment Variables** (Mark as Sensitive)
   - `AWS_ACCESS_KEY_ID`
   - `AWS_SECRET_ACCESS_KEY`
   - `AWS_DEFAULT_REGION`

### Step 2: Prepare Local Configuration

```bash
cd apps/app1/dev
cp terraform.tfvars.example terraform.tfvars
```

Edit `terraform.tfvars`:

```hcl
# AWS Configuration
aws_region = "us-east-2"
key_pair_name = "app1-dev-key"

# Project Configuration
project_name = "app1"
resource_name = "app1-dev"
environment = "dev"

# Instance Configuration
instance_count = 1
instance_type = "t2.micro"
volume_size = 8

# Service Configuration
# (No additional service configuration needed)
```

### Step 3: Deploy

```bash
# Initialize Terraform
terraform init

# Review plan
terraform plan

# Apply configuration
terraform apply
```

### Step 4: Verify

```bash
# Get outputs
terraform output

# Check instance
aws ec2 describe-instances \
  --filters "Name=tag:Name,Values=app1-dev" \
  --region us-east-2

# SSH to instance
ssh -i ~/.ssh/app1-dev-key.pem ubuntu@<instance-ip>
```

---

## Backend Infrastructure

### Available Modules

The repository includes example backend infrastructure modules:

1. **Storage Module** (`modules/base/storage/`)

   - Example S3 bucket
   - Example DynamoDB table
   - KMS key

2. **Lambda Module** (`modules/base/lambda/`)

   - Example Lambda function
   - IAM roles and policies

3. **Lambda Layers Module** (`modules/base/lambda-layers/`)

   - Example Lambda layer

4. **API Gateway Module** (`modules/base/api-gateway/`)

   - REST API
   - Example resource and method
   - Lambda integration

5. **Kinesis Module** (`modules/base/kinesis/`)

   - Example Kinesis stream

6. **Cognito Module** (`modules/base/cognito/`)

   - User Pool
   - Identity Pool
   - IAM roles

7. **S3 Lambda Permissions Module** (`modules/base/s3-lambda-permissions/`)
   - S3 event permissions

### Usage Example

See `apps/app1/dev/backend_infrastructure.tf` for complete example:

```hcl
# Storage
module "storage" {
  source = "../../../modules/base/storage"

  app_name = "app1"
  environment = "dev"
  aws_region = "us-west-1"
  create_kms_key = true
}

# Lambda
module "lambda_functions" {
  source = "../../../modules/base/lambda"

  app_name = "app1"
  environment = "dev"
  aws_region = "us-west-1"

  environment_variables = {
    STAGE = "dev"
    TABLE_NAME = module.storage.example_table_name
  }
}

# API Gateway
module "api_gateway" {
  source = "../../../modules/base/api-gateway"

  app_name = "app1"
  environment = "dev"
  example_function_arn = module.lambda_functions.example_function_arn
}
```

**Note**: Backend infrastructure modules are examples only. They use local module sources, not Terraform Cloud Registry. To publish them, follow the same workflow as other modules.

---

## User Data Architecture

### Hybrid User Data Flow

EC2 instances use a hybrid user data approach:

1. **Base Setup** (`base_server.sh`):

   - Docker, Docker Compose
   - Nginx
   - CloudWatch Agent
   - AWS CLI v2

2. **App-Specific** (`app1_specific.sh`):

   - App-specific configurations

3. **Common Functions** (`common_functions.sh`):
   - Shared utilities
   - Logging functions

### Execution Flow

```
EC2 Instance Boots
    ↓
hybrid_user_data.sh executes
    ↓
1. base_server.sh (Docker, Nginx, CloudWatch)
    ↓
2. common_functions.sh (utilities)
    ↓
3. app1_specific.sh (optional services)
    ↓
Instance Ready
```

### User Data Script Structure

```
modules/base/ec2/user_data/
├── base_server.sh          # Common: Docker, Docker Compose, Nginx, CloudWatch, AWS CLI
├── common_functions.sh     # Shared utility functions
└── hybrid_user_data.sh    # Orchestrator script

apps/app1/dev/user_data/
└── app1_specific.sh      # App-specific configuration (if needed)

apps/app1/prod/user_data/
└── app1_specific.sh      # App-specific configuration (if needed)
```

---

## Security Best Practices

### ✅ Sensitive Data Protection

- **Never commit** `terraform.tfvars` with actual passwords or API keys
- **Use placeholders** in example files: `CHANGE_ME_TO_STRONG_PASSWORD`
- **Use environment variables** or Terraform Cloud secrets for sensitive values
- **Mark sensitive variables** with `sensitive = true` in `variables.tf`
- **Verify `.gitignore`** protects `*.tfvars` files

### ✅ Credentials Management

- Use IAM roles with least privilege
- Rotate credentials regularly
- Store secrets in Terraform Cloud or AWS Secrets Manager
- Never hardcode credentials in code

---

## Troubleshooting

### Common Issues

#### 1. Module Not Found

```
Error: Failed to download module
```

**Solution**:

- Verify module is published to Terraform Cloud Registry
- Check module path: `app.terraform.io/YourOrg/[module]/aws`
- Verify version tag exists: `git tag -l`
- Ensure you're authenticated: `terraform login`

#### 2. Authentication Issues

```
Error: authentication required
```

**Solution**:

```bash
terraform login
```

#### 3. Variable Not Set

```
Error: Required variable not set
```

**Solution**:

- Check `terraform.tfvars` file exists
- Verify Terraform Cloud workspace variables
- Review `variables.tf` for required variables

#### 4. Resource Already Exists

```
Error: resource already exists
```

**Solution**:

```bash
terraform import aws_resource.example resource-id
```

#### 5. SSH Key Not Found

```
Error: InvalidKeyPair.NotFound
```

**Solution**:

```bash
# Create key pair in correct region
aws ec2 create-key-pair \
  --key-name app1-dev-key \
  --region us-east-2 \
  --query 'KeyMaterial' \
  --output text > ~/.ssh/app1-dev-key.pem

chmod 400 ~/.ssh/app1-dev-key.pem
```

#### 6. User Data Script Fails

```
Instance starts but services not running
```

**Solution**:

```bash
# SSH to instance
ssh -i ~/.ssh/key.pem ubuntu@<instance-ip>

# Check logs
sudo cat /var/log/app/setup.log
sudo journalctl -u app1.service
sudo tail -f /var/log/cloud-init-output.log

# Check service status
sudo systemctl status app1
```

---

## Documentation

### Complete Guides

- **[IMPLEMENTATION_GUIDE.md](IMPLEMENTATION_GUIDE.md)** - Complete end-to-end implementation guide
  - Detailed Terraform Cloud setup
  - Module publishing workflow
  - Workspace configuration
  - Deployment procedures
  - Troubleshooting

### Module Documentation

Each module has its own README.md:

- [VPC Module](modules/base/vpc/README.md)
- [EC2 Module](modules/base/ec2/README.md)
- [Route53 Module](modules/base/route53/README.md)
- [CloudWatch Module](modules/base/cloudwatch/README.md)
- [Storage Module](modules/base/storage/README.md)
- [Lambda Module](modules/base/lambda/README.md)

### Application Documentation

- [App1 Dev](apps/app1/dev/README.md)
- [App1 Prod](apps/app1/prod/README.md)

---

## Quick Reference

### Module Publishing

```bash
# 1. Create Git tag
git tag vpc-v1.0.1

# 2. Push tag
git push origin vpc-v1.0.1

# 3. Publish in Terraform Cloud
# Go to Registry → Private → Publish Module
```

### Module Usage

```hcl
module "vpc" {
  source = "app.terraform.io/YourOrg/vpc/aws"
  version = "1.0.1"

  # Configuration...
}
```

### Deployment

```bash
terraform init
terraform plan
terraform apply
```

---

**This repository provides a complete infrastructure-as-code solution with reusable modules published to Terraform Cloud Private Registry.** 🚀