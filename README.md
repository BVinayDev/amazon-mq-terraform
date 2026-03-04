# Amazon MQ (RabbitMQ) Terraform Infrastructure

[![Terraform](https://img.shields.io/badge/terraform-%235835CC.svg?style=for-the-badge&logo=terraform&logoColor=white)](https://www.terraform.io/)
[![AWS](https://img.shields.io/badge/AWS-%23FF9900.svg?style=for-the-badge&logo=amazon-aws&logoColor=white)](https://aws.amazon.com/)
[![RabbitMQ](https://img.shields.io/badge/rabbitmq-%23FF6600.svg?style=for-the-badge&logo=rabbitmq&logoColor=white)](https://www.rabbitmq.com/)

> **Enterprise-grade, multi-environment Terraform infrastructure for Amazon MQ (RabbitMQ) with ECS integration, Security Groups, Route 53 DNS, and automated disaster recovery.**

## 📋 Table of Contents

- [Overview](#overview)
- [Architecture](#architecture)
- [Prerequisites](#prerequisites)
- [Quick Start](#quick-start)
- [Deployment Guide](#deployment-guide)
- [Environment Configurations](#environment-configurations)
- [Connection Testing](#connection-testing)
- [Troubleshooting](#troubleshooting)
- [Security](#security)
- [Cost Optimization](#cost-optimization)
- [Contributing](#contributing)

---

## 🎯 Overview

This Terraform project provisions a complete Amazon MQ (RabbitMQ) infrastructure across multiple environments (dev, qa, perf, prod) with:

- **VPC & Networking** with private subnets and NAT gateways
- **Security Groups** with least-privilege access controls
- **Amazon MQ** brokers with CloudWatch monitoring
- **ECS Fargate** clusters for message consumers
- **Route 53** DNS with health checks
- **Multi-region DR** for production (optional)
- **Secrets Manager** for credential management
- **Auto-scaling** based on CPU utilization

### Key Features

| Feature | Dev | QA | Perf | Prod |
|---------|-----|-----|------|------|
| MQ Instance | mq.t3.micro | mq.t3.micro | mq.m5.large | mq.m5.large |
| Deployment Mode | Single-AZ | Single-AZ | Multi-AZ | Multi-AZ |
| ECS Tasks | 1 | 2 | 10+ | 5+ (auto-scaling) |
| Auto-scaling | ❌ | ❌ | ✅ | ✅ |
| Route 53 DNS | ❌ | ✅ | ✅ | ✅ |
| Multi-region DR | ❌ | ❌ | ❌ | ✅ |
| CloudWatch Alarms | Basic | Basic | Full | Full |

---

## 🏗️ Architecture

```
┌─────────────────────────────────────────────────────────────────┐
│                        ROUTE 53 DNS                             │
│                   mq.company.com (Weighted)                     │
│              ┌─────────────┐    ┌─────────────┐                 │
│              │ US-East-1   │    │ US-West-2   │                 │
│              │   100%      │    │    0%       │                 │
│              └──────┬──────┘    └─────────────┘                 │
└─────────────────────┼───────────────────────────────────────────┘
                      │
                      ▼
┌─────────────────────────────────────────────────────────────────┐
│                    US-EAST-1 (Primary)                          │
│  ┌──────────────────────────────────────────────────────────┐   │
│  │                      VPC (10.0.0.0/16)                   │   │
│  │  ┌──────────────┐        ┌─────────────────────────────┐ │   │
│  │  │   ECS Cluster│        │      Amazon MQ Broker       │ │   │
│  │  │              │        │  ┌─────────────────────┐    │ │   │
│  │  │  ┌────────┐  │        │  │  RabbitMQ 3.11      │    │ │   │
│  │  │  │ Task 1 │  │        │  │  mq.m5.large        │    │ │   │
│  │  │  │ Task 2 │  │◄──────►│  │  Multi-AZ           │    │ │   │
│  │  │  │ Task N │  │ AMQPS  │  │  Port 5671          │    │ │   │
│  │  │  └────────┘  │ 5671   │  └─────────────────────┘    │ │   │
│  │  │              │        │                             │ │   │
│  │  │ SG: ecs-tasks-sg      │  SG: amazonmq-sg            │ │   │
│  │  └──────────────┘        └─────────────────────────────┘ │   │
│  └──────────────────────────────────────────────────────────┘   │
└─────────────────────────────────────────────────────────────────┘
```

---

## 📦 Prerequisites

### Required Tools

| Tool | Version | Purpose |
|------|---------|---------|
| [Terraform](https://www.terraform.io/downloads.html) | >= 1.0.0 | Infrastructure as Code |
| [AWS CLI](https://aws.amazon.com/cli/) | >= 2.0 | AWS API access |
| [PowerShell](https://docs.microsoft.com/powershell/scripting/install/installing-powershell) | >= 5.1 | Script execution |

### AWS Requirements

1. **AWS Account** with appropriate permissions
2. **IAM User/Role** with these permissions:
   ```json
   {
     "Version": "2012-10-17",
     "Statement": [
       {
         "Effect": "Allow",
         "Action": [
           "ec2:*",
           "ecs:*",
           "ecr:*",
           "iam:*",
           "logs:*",
           "mq:*",
           "route53:*",
           "secretsmanager:*",
           "sns:*",
           "cloudwatch:*",
           "kms:*"
         ],
         "Resource": "*"
       }
     ]
   }
   ```

3. **S3 Bucket** for Terraform state (create manually first):
   ```powershell
   aws s3 mb s3://amazon-mq-terraform-state --region us-east-1
   aws dynamodb create-table \
     --table-name terraform-locks \
     --attribute-definitions AttributeName=LockID,AttributeType=S \
     --key-schema AttributeName=LockID,KeyType=HASH \
     --billing-mode PAY_PER_REQUEST \
     --region us-east-1
   ```

4. **Route 53 Hosted Zone** (for qa/perf/prod environments)

---

## 🚀 Quick Start

### 1. Clone or Create Project Structure

```powershell
# Option A: If using Git
git clone https://github.com/your-org/amazon-mq-terraform.git
cd amazon-mq-terraform

# Option B: If using the PowerShell script
cd C:\amazon-mq-terraform
```

### 2. Configure AWS Credentials

```powershell
# Configure AWS CLI
aws configure
# Enter your AWS Access Key ID
# Enter your AWS Secret Access Key
# Default region: us-east-1
# Default output format: json

# Or set environment variables
$env:AWS_ACCESS_KEY_ID = "your-access-key"
$env:AWS_SECRET_ACCESS_KEY = "your-secret-key"
$env:AWS_DEFAULT_REGION = "us-east-1"
```

### 3. Deploy Development Environment

```powershell
# Navigate to dev environment
cd environments\dev

# Initialize Terraform
terraform init

# Review the plan
terraform plan -var-file="terraform.tfvars"

# Apply the infrastructure
terraform apply -var-file="terraform.tfvars"

# Get outputs
terraform output
```

---

## 📖 Deployment Guide

### Environment Deployment Steps

#### 1. Development (Dev)

```powershell
# Navigate to dev environment
cd C:\amazon-mq-terraform\environments\dev

# Run deployment script (if using PowerShell helper)
..\..\Deploy-Environment.ps1 -Environment dev -Action apply

# Or manually:
terraform init
terraform plan -var-file="terraform.tfvars"
terraform apply -var-file="terraform.tfvars"
```

**Dev Configuration:**
- MQ Instance: `mq.t3.micro` (Single-AZ)
- ECS Tasks: 1
- No Route 53 (direct endpoint)
- Cost: ~$50/month

#### 2. QA Environment

```powershell
cd C:\amazon-mq-terraform\environments\qa

terraform init
terraform plan -var-file="terraform.tfvars"
terraform apply -var-file="terraform.tfvars"
```

**QA Configuration:**
- MQ Instance: `mq.t3.micro` (Single-AZ)
- ECS Tasks: 2
- Route 53: `qa.company.com`
- Cost: ~$100/month

#### 3. Performance Testing (Perf)

```powershell
cd C:\amazon-mq-terraform\environments\perf

terraform init
terraform plan -var-file="terraform.tfvars"
terraform apply -var-file="terraform.tfvars"
```

**Perf Configuration:**
- MQ Instance: `mq.m5.large` (Multi-AZ)
- ECS Tasks: 10+ (auto-scaling 5-50)
- Route 53: `perf.company.com`
- Cost: ~$800/month

#### 4. Production (Prod)

```powershell
cd C:\amazon-mq-terraform\environments\prod

# Review plan carefully
terraform plan -var-file="terraform.tfvars" -out=tfplan

# Apply with approval
terraform apply tfplan
```

**Prod Configuration:**
- MQ Instance: `mq.m5.large` (Multi-AZ)
- ECS Tasks: 5+ (auto-scaling 5-100)
- Route 53: `mq.company.com`
- Multi-region DR: Enabled (US-West-2)
- Cost: ~$1,500/month

---

## 🔧 Environment Configurations

### Development (`environments/dev/terraform.tfvars`)

```hcl
environment = "dev"
aws_region  = "us-east-1"

vpc_cidr             = "10.0.0.0/16"
availability_zones   = ["us-east-1a", "us-east-1b"]

mq_instance_type   = "mq.t3.micro"
mq_deployment_mode = "SINGLE_INSTANCE"
mq_engine_version  = "3.11.20"

ecs_task_count = 1
ecs_cpu        = "256"
ecs_memory     = "512"

enable_dr         = false
route53_zone_name = ""

alert_email = "dev-alerts@company.com"
```

### Production (`environments/prod/terraform.tfvars`)

```hcl
environment = "prod"
aws_region  = "us-east-1"

vpc_cidr             = "10.3.0.0/16"
availability_zones   = ["us-east-1a", "us-east-1b", "us-east-1c"]

mq_instance_type   = "mq.m5.large"
mq_deployment_mode = "CLUSTER_MULTI_AZ"
mq_engine_version  = "3.11.20"

ecs_task_count = 5
ecs_cpu        = "1024"
ecs_memory     = "2048"

enable_autoscaling = true
min_task_count     = 5
max_task_count     = 100

enable_dr         = true
secondary_region  = "us-west-2"
route53_zone_name = "company.com"

alert_email = "prod-alerts@company.com"
```

---

## 🧪 Connection Testing

### Test 1: Telnet from Local Machine (VPN Required)

```powershell
# Get MQ endpoint
$mqEndpoint = terraform output -raw mq_endpoint

# Test connectivity
telnet $mqEndpoint 5671

# Expected output:
# Trying 10.0.1.45...
# Connected to b-xxx.mq.us-east-1.amazonaws.com.
# Escape character is '^]'.
```

### Test 2: From ECS Task

```powershell
# Get cluster and task info
$cluster = terraform output -raw ecs_cluster_name
$tasks = aws ecs list-tasks --cluster $cluster --query 'taskArns[0]' --output text

# Execute telnet test
aws ecs execute-command `
  --cluster $cluster `
  --task $tasks `
  --container mq-consumer `
  --interactive `
  --command "/bin/sh -c 'telnet $mqEndpoint 5671'"
```

### Test 3: Java Application Test

```powershell
# Run Java connection test from ECS
aws ecs execute-command `
  --cluster $cluster `
  --task $tasks `
  --container mq-consumer `
  --interactive `
  --command "/bin/sh -c 'java -cp app.jar ConnectionTest'"
```

### Test 4: Security Group Validation

```powershell
# Verify Security Group rules
aws ec2 describe-security-groups `
  --filters Name=group-name,Values=*ecs-tasks-sg* `
  --query 'SecurityGroups[0].IpPermissionsEgress'

# Should show:
# {
#   "IpProtocol": "tcp",
#   "FromPort": 5671,
#   "ToPort": 5671,
#   "UserIdGroupPairs": [{"GroupId": "sg-xxx"}]
# }
```

---

## 🔍 Troubleshooting

### Common Issues

#### 1. Connection Timeout

**Symptom:** Telnet hangs at "Trying 10.0.x.x..."

**Solutions:**
```powershell
# Check Security Group rules
aws ec2 describe-security-groups --group-ids sg-xxxxx

# Verify ECS task security group has outbound 5671
# Verify MQ security group has inbound 5671 from ECS SG

# Check VPC routing
aws ec2 describe-route-tables --filters Name=vpc-id,Values=vpc-xxxxx
```

#### 2. Terraform State Lock

**Symptom:** "Error acquiring the state lock"

**Solution:**
```powershell
# Force unlock (use with caution)
terraform force-unlock <LOCK_ID>

# Or wait 10 minutes for automatic expiration
```

#### 3. MQ Broker Creation Fails

**Symptom:** "Invalid instance type" or "Insufficient capacity"

**Solution:**
```powershell
# Check available instance types in region
aws mq describe-broker-instance-options

# Try different availability zones
# Or request AWS support for capacity increase
```

#### 4. ECS Task Won't Start

**Symptom:** Task stuck in PENDING or STOPPED

**Solutions:**
```powershell
# Check task status
aws ecs describe-tasks --cluster <cluster> --tasks <task-id>

# View logs
aws logs tail /aws/ecs/<cluster>/app --follow

# Common causes:
# - Image not found in ECR
# - Secrets Manager permissions missing
# - Security group blocking outbound 5671
```

---

## 🔒 Security

### Security Best Practices

1. **Secrets Management**
   - MQ credentials stored in AWS Secrets Manager
   - Automatic rotation supported
   - ECS tasks access via IAM roles

2. **Network Security**
   - Private subnets only (no public IPs)
   - NAT Gateways for outbound internet
   - Security Group references (not CIDR blocks)

3. **Encryption**
   - MQ: TLS 1.2+ (AMQPS port 5671)
   - Secrets: AWS KMS encryption
   - ECR: Image encryption at rest

4. **IAM Roles**
   - ECS Execution Role: ECR pull, CloudWatch logs
   - ECS Task Role: Application permissions
   - Least privilege principle

### Security Group Rules

| Source | Destination | Port | Protocol | Purpose |
|--------|-------------|------|----------|---------|
| ECS Tasks | Amazon MQ | 5671 | TCP | AMQPS messaging |
| ECS Tasks | Internet | 443 | TCP | AWS API access |
| VPC | Amazon MQ | 443 | TCP | Web console |

---

## 💰 Cost Optimization

### Monthly Cost Estimates

| Environment | MQ | ECS | Networking | Total |
|-------------|-----|-----|------------|-------|
| Dev | $15 | $10 | $35 | ~$60 |
| QA | $15 | $25 | $35 | ~$75 |
| Perf | $300 | $400 | $100 | ~$800 |
| Prod | $600 | $500 | $200 | ~$1,300 |
| Prod + DR | $1,200 | $500 | $300 | ~$2,000 |

### Cost Saving Tips

1. **Dev/QA:** Use `mq.t3.micro` and single-AZ
2. **Auto-scaling:** Scale ECS tasks to zero when not needed
3. **Reserved Instances:** For production MQ brokers
4. **Spot Instances:** Not applicable for MQ, but consider for ECS

---

## 🧹 Cleanup

### Destroy Environment

```powershell
# Navigate to environment
cd environments\dev

# Review what will be destroyed
terraform plan -destroy -var-file="terraform.tfvars"

# Destroy infrastructure
terraform destroy -var-file="terraform.tfvars"

# Confirm with 'yes'
```

⚠️ **Warning:** This will delete all resources including MQ data. Backup important messages first.

---

## 🤝 Contributing

1. Fork the repository
2. Create a feature branch: `git checkout -b feature/amazing-feature`
3. Commit changes: `git commit -m 'Add amazing feature'`
4. Push to branch: `git push origin feature/amazing-feature`
5. Open a Pull Request

---

## 📄 License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

---

## 📞 Support

- **Issues:** [GitHub Issues](https://github.com/your-org/amazon-mq-terraform/issues)
- **Documentation:** [Terraform AWS Provider](https://registry.terraform.io/providers/hashicorp/aws/latest/docs)
- **AWS Support:** [Amazon MQ Documentation](https://docs.aws.amazon.com/amazon-mq/)

---

## 🙏 Acknowledgments

- [Terraform AWS Modules](https://github.com/terraform-aws-modules)
- [AWS Amazon MQ Best Practices](https://docs.aws.amazon.com/amazon-mq/latest/developer-guide/best-practices.html)
- [RabbitMQ Documentation](https://www.rabbitmq.com/documentation.html)

---

**Happy Messaging! 🚀**
