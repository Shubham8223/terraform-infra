# Complete Implementation Guide

## Table of Contents

1. [Overview](#overview)
2. [Prerequisites](#prerequisites)
3. [Repository Structure](#repository-structure)
4. [Terraform Cloud Setup](#terraform-cloud-setup)
5. [Module Development](#module-development)
6. [Publishing Modules to Terraform Cloud Registry](#publishing-modules-to-terraform-cloud-registry)
7. [Creating Workspaces](#creating-workspaces)
8. [Deploying Applications](#deploying-applications)
9. [Module Usage Examples](#module-usage-examples)
10. [Backend Infrastructure](#backend-infrastructure)
11. [Troubleshooting](#troubleshooting)

---

## Overview

This repository contains a complete Terraform infrastructure setup with:

- **Base Modules**: Reusable Terraform modules for AWS resources
- **Applications**: App-specific infrastructure configurations
- **Backend Infrastructure**: Lambda, API Gateway, S3, DynamoDB, Kinesis, Cognito modules

The architecture follows a modular approach where base modules are published to Terraform Cloud Private Registry and consumed by application configurations.

---

## Prerequisites

### Required Tools

```bash
# AWS CLI
aws --version          # AWS CLI v2 recommended
aws configure          # Configure AWS credentials

# Terraform
terraform --version    # Terraform >= 1.0

# Git
git --version          # For version control

# Optional: Graphviz (for visualizing Terraform graphs)
brew install graphviz  # macOS
apt install graphviz   # Ubuntu
```

### Required AWS Resources

1. **AWS Account(s)** with appropriate permissions
2. **IAM User** for Terraform Cloud with `AdministratorAccess` policy
3. **SSH Key Pairs** in each AWS region you plan to use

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
│       ├── storage/             # S3, DynamoDB, KMS
│       ├── lambda/              # Lambda functions
│       ├── lambda-layers/       # Lambda layers
│       ├── api-gateway/         # API Gateway
│       ├── kinesis/             # Kinesis streams
│       ├── cognito/             # Cognito User/Identity pools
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
└── README.md
```

---

## Terraform Cloud Setup

### Step 1: Create Terraform Cloud Account

1. Go to [https://app.terraform.io](https://app.terraform.io)
2. Sign up for a free account
3. Create an organization (e.g., "YourOrg")

### Step 2: Configure AWS Credentials

1. **Create IAM User in AWS**:

   ```bash
   # Create IAM user
   aws iam create-user --user-name terraform-cloud

   # Attach AdministratorAccess policy
   aws iam attach-user-policy \
     --user-name terraform-cloud \
     --policy-arn arn:aws:iam::aws:policy/AdministratorAccess

   # Create access key
   aws iam create-access-key --user-name terraform-cloud
   ```

2. **Save Credentials**:
   - Access Key ID: `AKIA...`
   - Secret Access Key: `...`
   - Keep these secure!

### Step 3: Connect Repository

1. In Terraform Cloud, go to **Settings** → **Version Control**
2. Connect your Git provider (GitHub, GitLab, etc.)
3. Authorize Terraform Cloud to access your repositories

---

## Module Development

### Module Structure

Each module must have the following structure:

```
modules/base/[module-name]/
├── terraform.tf      # Version constraints and providers
├── main.tf           # Core resource definitions
├── variables.tf      # Input variables with descriptions
├── outputs.tf        # Output values with descriptions
└── README.md         # Module documentation
```

### Required Files

#### `terraform.tf`

```hcl
terraform {
  required_version = ">= 1.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}
```

#### `variables.tf`

```hcl
variable "app_name" {
  description = "Application name"
  type        = string
  default     = "app1"
}

variable "environment" {
  description = "Environment name (dev, staging, prod)"
  type        = string
}
```

#### `outputs.tf`

```hcl
output "example_output" {
  description = "Description of the output"
  value       = aws_resource.example.arn
}
```

#### `README.md`

Must include:

- Module description
- Requirements table
- Providers table
- Resources table
- Inputs table (with descriptions)
- Outputs table (with descriptions)
- Usage examples

---

## Publishing Modules to Terraform Cloud Registry

### Step 1: Prepare Modules

Ensure all modules are complete and tested:

```bash
# Verify module structure
cd modules/base/vpc
ls -la
# Should show: terraform.tf, main.tf, variables.tf, outputs.tf, README.md

# Validate Terraform syntax
terraform init
terraform validate
```

### Step 2: Create Git Tags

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

### Step 3: Publish to Registry

1. **Login to Terraform Cloud**

   - Go to [https://app.terraform.io](https://app.terraform.io)
   - Select your organization

2. **Navigate to Registry**

   - Go to **Registry** → **Private** → **Publish Module**

3. **Connect Repository**

   - Select your Git provider
   - Choose the repository containing your modules

4. **Publish Each Module**

   For each module:

   - Click **"Publish Module"**
   - Select repository
   - Choose module path: `modules/base/[module-name]`
   - Terraform Cloud will detect the tag and version
   - Click **"Publish Module"**

5. **Verify Publishing**
   - Go to **Registry** → **Private**
   - You should see all published modules
   - Each module should show version `1.0.1`

### Step 4: Update Module Versions

When you make changes:

1. Update the version in your module
2. Create a new Git tag: `git tag vpc-v1.0.2`
3. Push the tag: `git push origin vpc-v1.0.2`
4. Terraform Cloud will automatically detect and publish the new version

---

## Creating Workspaces

### Step 1: Create Workspace

1. In Terraform Cloud, go to **Workspaces**
2. Click **"New Workspace"**
3. Choose **"Version control workflow"**
4. Select your Git provider and repository

### Step 2: Configure Workspace

1. **Workspace Name**: `app1-dev`
2. **Working Directory**: `apps/app1/dev`
3. **Terraform Version**: `1.0.0` or higher

### Step 3: Configure Variables

Go to **Variables** tab and add:

#### **Terraform Variables**

```hcl
# Required
aws_region = "us-east-2"
project_name = "app1"
environment = "dev"
key_pair_name = "app1-dev-key"

# Optional
vpc_cidr = "10.0.0.0/16"
instance_count = 1
instance_type = "t2.micro"
volume_size = 8
```

#### **Environment Variables** (Mark as Sensitive)

```
AWS_ACCESS_KEY_ID = "AKIA..."
AWS_SECRET_ACCESS_KEY = "..." (sensitive)
AWS_DEFAULT_REGION = "us-east-2"
```

### Step 4: Configure Run Triggers (Optional)

- **Workspace**: Select workspace that triggers this one
- **Run**: `terraform plan` or `terraform apply`

---

## Deploying Applications

### Step 1: Prepare Configuration

1. **Copy example variables**:

   ```bash
   cd apps/app1/dev
   cp terraform.tfvars.example terraform.tfvars
   ```

2. **Edit `terraform.tfvars`**:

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

### Step 2: Initialize Terraform

```bash
cd apps/app1/dev
terraform init
```

This will:

- Download modules from Terraform Cloud Registry
- Initialize backend
- Download providers

### Step 3: Plan Deployment

```bash
terraform plan
```

Review the plan to ensure:

- Correct resources will be created
- Correct module versions are used
- No unexpected changes

### Step 4: Apply Configuration

```bash
terraform apply
```

Confirm with `yes` when prompted.

### Step 5: Verify Deployment

```bash
# Get outputs
terraform output

# Check instance status
aws ec2 describe-instances \
  --filters "Name=tag:Name,Values=app1-dev" \
  --region us-east-2

# SSH to instance
ssh -i ~/.ssh/app1-dev-key.pem ubuntu@<instance-ip>
```

---

## Module Usage Examples

### VPC Module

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

### EC2 Module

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

### Route53 Module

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

### Storage Module (Backend Infrastructure)

```hcl
module "storage" {
  source = "../../../modules/base/storage"

  app_name           = "app1"
  app_name_capitalized = "App1"
  environment        = "dev"
  aws_region         = "us-west-1"
  create_kms_key     = true

  common_tags = {
    Environment = "dev"
    Project     = "App1"
    ManagedBy   = "Terraform"
  }
}
```

### Lambda Module (Backend Infrastructure)

```hcl
module "lambda_functions" {
  source = "../../../modules/base/lambda"

  app_name  = "app1"
  environment = "dev"
  aws_region = "us-west-1"
  lambda_runtime = "python3.12"
  lambda_handler = "lambda_function.lambda_handler"

  environment_variables = {
    STAGE     = "dev"
    LOG_LEVEL = "INFO"
    TABLE_NAME = module.storage.example_table_name
    BUCKET_NAME = module.storage.example_bucket_name
  }

  iam_policy_actions = [
    "s3:GetObject",
    "s3:PutObject",
    "dynamodb:GetItem",
    "dynamodb:PutItem"
  ]

  iam_policy_resources = [
    "${module.storage.example_bucket_arn}/*",
    "arn:aws:dynamodb:${var.aws_region}:*:table/${module.storage.example_table_name}"
  ]
}
```

### API Gateway Module

```hcl
module "api_gateway" {
  source = "../../../modules/base/api-gateway"

  app_name  = "app1"
  environment = "dev"
  example_function_arn = module.lambda_functions.example_function_arn

  common_tags = {
    Environment = "dev"
    Project     = "App1"
  }
}
```

---

## Backend Infrastructure

### Complete Backend Stack

The backend infrastructure includes:

1. **Storage Module**: S3, DynamoDB, KMS
2. **Lambda Layers Module**: Shared Lambda dependencies
3. **Lambda Functions Module**: Example Lambda function
4. **API Gateway Module**: REST API with Lambda integration
5. **Kinesis Module**: Example Kinesis stream
6. **Cognito Module**: User authentication
7. **S3 Lambda Permissions**: Event triggers

### Usage Example

See `apps/app1/dev/backend_infrastructure.tf` for complete example.

```hcl
# Storage
module "storage" {
  source = "../../../modules/base/storage"
  # ... configuration
}

# Lambda Layers
module "lambda_layers" {
  source = "../../../modules/base/lambda-layers"
  # ... configuration
}

# Lambda Functions
module "lambda_functions" {
  source = "../../../modules/base/lambda"
  # ... configuration
}

# API Gateway
module "api_gateway" {
  source = "../../../modules/base/api-gateway"
  # ... configuration
}
```

---

## Module Flow Architecture

```
┌─────────────────────────────────────────────┐
│          Application Layer (apps/)          │
│  ┌─────────────────────────────────────┐    │
│  │  App1 (dev/prod)                    │    │
│  │  - main.tf                          │    │
│  │  - backend_infrastructure.tf        │    │
│  └──────────────┬──────────────────────┘    │
└─────────────────┼───────────────────────────┘
                  │
                  │ Uses modules from Registry
                  │
┌─────────────────▼────────────────────────────┐
│      Terraform Cloud Private Registry        │
│  ┌──────────────────────────────────────┐    │
│  │  app.terraform.io/YourOrg/vpc/aws    │    │
│  │  app.terraform.io/YourOrg/ec2/aws    │    │
│  │  app.terraform.io/YourOrg/route53/aws│    │
│  │  app.terraform.io/YourOrg/storage/aws│    │
│  │  app.terraform.io/YourOrg/lambda/aws │    │
│  └──────────────────────────────────────┘    │
└─────────────────┬────────────────────────────┘
                  │
                  │ Published from Git tags
                  │
┌─────────────────▼────────────────────────────┐
│      Base Modules (modules/base/)            │
│  ┌──────────────────────────────────────┐    │
│  │  vpc/                                │    │
│  │  ec2/                                │    │
│  │  route53/                            │    │ 
│  │  storage/                            │    │
│  │  lambda/                             │    │
│  │  api-gateway/                        │    │
│  │  kinesis/                            │    │
│  │  cognito/                            │    │
│  └──────────────────────────────────────┘    │
└─────────────────┬────────────────────────────┘
                  │
                  │ Creates AWS resources
                  │
┌─────────────────▼───────────────────────────┐
│           AWS Resources                     │
│  - VPC, Subnets, IGW                        │
│  - EC2 Instances                            │
│  - S3 Buckets, DynamoDB Tables              │
│  - Lambda Functions                         │
│  - API Gateway                              │
│  - Kinesis Streams                          │
│  - Cognito Pools                            │
└─────────────────────────────────────────────┘
```

---

## User Data Architecture

### Hybrid User Data Flow

The EC2 module uses a hybrid user data approach:

1. **Base Setup** (`base_server.sh`):

   - Docker, Docker Compose
   - Nginx
   - CloudWatch Agent
   - AWS CLI v2

2. **App-Specific** (`app1_specific.sh`):

   - App-specific configurations
   - Custom Nginx locations

3. **Common Functions** (`common_functions.sh`):
   - Shared utilities
   - Logging functions
   - Service management

### Execution Flow

```
EC2 Instance Boots
    ↓
hybrid_user_data.sh executes
    ↓
1. Run base_server.sh
   - Install Docker, Nginx, CloudWatch
    ↓
2. Copy common_functions.sh
   - Make utilities available
    ↓
3. Download app-specific script
   - From app/user_data/[app]_specific.sh
    ↓
4. Execute app-specific script
   - Install optional services
   - Configure application
    ↓
Instance Ready
```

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
# Login to Terraform Cloud
terraform login

# Verify credentials in workspace
# Go to Workspace → Variables → Check AWS credentials
```

#### 3. Variable Not Set

```
Error: Required variable not set
```

**Solution**:

- Check `terraform.tfvars` file exists
- Verify all required variables are set
- Check Terraform Cloud workspace variables
- Review `variables.tf` for required variables

#### 4. Resource Already Exists

```
Error: resource already exists
```

**Solution**:

- Import existing resource: `terraform import`
- Or destroy and recreate: `terraform destroy && terraform apply`
- Check for existing resources in AWS Console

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

## Best Practices

### 1. Version Management

- Use semantic versioning: `v1.0.1`, `v1.0.2`, `v1.1.0`
- Tag modules before publishing
- Document breaking changes in CHANGELOG

### 2. Module Design

- Keep modules focused and single-purpose
- Use variables for all configurable values
- Provide sensible defaults
- Document all inputs and outputs

### 3. Security

- Mark sensitive variables as sensitive in Terraform Cloud
- Use IAM roles with least privilege
- Enable encryption for S3 and DynamoDB
- Rotate credentials regularly

### 4. Testing

- Test modules in development first
- Use `terraform plan` to review changes
- Test in isolated AWS account
- Verify outputs after deployment

### 5. Documentation

- Keep README files up to date
- Document all variables and outputs
- Include usage examples
- Document dependencies between modules

---

## Quick Reference

### Module Publishing Checklist

- [ ] Module has `terraform.tf`, `main.tf`, `variables.tf`, `outputs.tf`, `README.md`
- [ ] All variables have descriptions
- [ ] All outputs have descriptions
- [ ] README includes usage examples
- [ ] Module tested and validated
- [ ] Git tag created: `git tag [module]-v[version]`
- [ ] Tag pushed: `git push origin --tags`
- [ ] Module published in Terraform Cloud Registry

### Workspace Configuration Checklist

- [ ] Workspace created with correct name
- [ ] Working directory set correctly
- [ ] Terraform version specified
- [ ] AWS credentials configured (environment variables)
- [ ] All required variables set
- [ ] Sensitive variables marked as sensitive
- [ ] Run triggers configured (if needed)

### Deployment Checklist

- [ ] `terraform.tfvars` file created and configured
- [ ] SSH key pairs created in all regions
- [ ] Terraform initialized: `terraform init`
- [ ] Plan reviewed: `terraform plan`
- [ ] Changes approved and applied: `terraform apply`
- [ ] Outputs verified: `terraform output`
- [ ] Instance accessible via SSH
- [ ] Services running correctly

---

## Next Steps

1. **Publish Modules**: Follow [Publishing Modules](#publishing-modules-to-terraform-cloud-registry) section
2. **Create Workspaces**: Follow [Creating Workspaces](#creating-workspaces) section
3. **Deploy Applications**: Follow [Deploying Applications](#deploying-applications) section
4. **Customize**: Modify modules and applications for your specific needs
5. **Monitor**: Set up CloudWatch alarms and monitoring
6. **Optimize**: Review costs and optimize resource usage

---

## Additional Resources

- **Module Documentation**: See individual `README.md` files in each module directory
- **Application Documentation**: See `README.md` files in `apps/app1/dev/` and `apps/app1/prod/`
- **Terraform Cloud Docs**: [https://developer.hashicorp.com/terraform/cloud-docs](https://developer.hashicorp.com/terraform/cloud-docs)
- **AWS Provider Docs**: [https://registry.terraform.io/providers/hashicorp/aws/latest/docs](https://registry.terraform.io/providers/hashicorp/aws/latest/docs)

---

**This guide provides a complete end-to-end implementation path from module development to application deployment using Terraform Cloud Private Registry.** 🚀