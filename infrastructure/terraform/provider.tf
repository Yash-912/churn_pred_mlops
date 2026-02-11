# Specify Terraform version
terraform {
  required_version = ">= 1.0"

  # Specify provider versions
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0" # Use AWS provider version 5.x
    }
  }
}

# Configure AWS provider
provider "aws" {
  region = var.aws_region # We'll define this in variables.tf

  # Add default tags to all resources (good practice!)
  default_tags {
    tags = {
      Project     = "churn-prediction"
      ManagedBy   = "Terraform"
      Environment = var.environment
      Owner       = "your-name" # Change this!
    }
  }
}