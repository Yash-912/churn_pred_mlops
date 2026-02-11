# AWS Region
variable "aws_region" {
  description = "AWS region where resources will be created"
  type        = string
  default     = "us-east-1"
}

# Environment (dev, staging, prod)
variable "environment" {
  description = "Environment name"
  type        = string
  default     = "dev"
}

# Project name
variable "project_name" {
  description = "Project name for resource naming"
  type        = string
  default     = "churn-prediction"
}

# Your name for bucket uniqueness
variable "owner_name" {
  description = "Your name for creating unique bucket names"
  type        = string
  # You'll provide this when running terraform
}

variable "github_org" {
  description = "GitHub organization or username"
  type        = string
  default     = "Yash-912" 
}

variable "github_repo" {
  description = "GitHub repository name"
  type        = string
  default     = "churn-prediction"
}

# VPC CIDR block
variable "vpc_cidr" {
  description = "CIDR block for VPC"
  type        = string
  default     = "10.0.0.0/16"
}

# Public subnet CIDRs
variable "public_subnet_1_cidr" {
  description = "CIDR block for public subnet 1"
  type        = string
  default     = "10.0.1.0/24"
}

variable "public_subnet_2_cidr" {
  description = "CIDR block for public subnet 2"
  type        = string
  default     = "10.0.2.0/24"
}

# Private subnet CIDRs
variable "private_subnet_1_cidr" {
  description = "CIDR block for private subnet 1"
  type        = string
  default     = "10.0.10.0/24"
}

variable "private_subnet_2_cidr" {
  description = "CIDR block for private subnet 2"
  type        = string
  default     = "10.0.11.0/24"
}