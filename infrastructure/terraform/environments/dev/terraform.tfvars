# Development Environment Configuration

environment  = "dev"
aws_region   = "us-east-1"
project_name = "churn-prediction"

# VPC Configuration
vpc_cidr              = "10.0.0.0/16"
public_subnet_1_cidr  = "10.0.1.0/24"
public_subnet_2_cidr  = "10.0.2.0/24"
private_subnet_1_cidr = "10.0.10.0/24"
private_subnet_2_cidr = "10.0.11.0/24"

# GitHub (for CI/CD)
github_org  = "your-github-username"
github_repo = "churn-prediction"

# Dev-specific settings
enable_deletion_protection = false
enable_backup             = false
log_retention_days        = 7