# Output bucket names (we'll need these later)
output "raw_data_bucket_name" {
  description = "Name of the raw data S3 bucket"
  value       = aws_s3_bucket.raw_data.id
}

output "raw_data_bucket_arn" {
  description = "ARN of the raw data S3 bucket"
  value       = aws_s3_bucket.raw_data.arn
}

output "processed_data_bucket_name" {
  description = "Name of the processed data S3 bucket"
  value       = aws_s3_bucket.processed_data.id
}

output "models_bucket_name" {
  description = "Name of the models S3 bucket"
  value       = aws_s3_bucket.models.id
}

output "mlflow_bucket_name" {
  description = "Name of the MLflow artifacts S3 bucket"
  value       = aws_s3_bucket.mlflow_artifacts.id
}

# Output region for reference
output "aws_region" {
  description = "AWS region where resources are created"
  value       = var.aws_region
}

# Summary output
output "infrastructure_summary" {
  description = "Summary of created infrastructure"
  value = {
    environment     = var.environment
    region          = var.aws_region
    buckets_created = 4
    bucket_names = [
      aws_s3_bucket.raw_data.id,
      aws_s3_bucket.processed_data.id,
      aws_s3_bucket.models.id,
      aws_s3_bucket.mlflow_artifacts.id
    ]
  }
}

output "ecr_api_repository_url" {
  description = "URL of the API ECR repository"
  value       = aws_ecr_repository.api.repository_url
}

output "ecr_api_repository_arn" {
  description = "ARN of the API ECR repository"
  value       = aws_ecr_repository.api.arn
}

output "ecr_training_repository_url" {
  description = "URL of the training ECR repository"
  value       = aws_ecr_repository.training.repository_url
}

output "ecr_batch_repository_url" {
  description = "URL of the batch ECR repository"
  value       = aws_ecr_repository.batch.repository_url
}

output "ecr_summary" {
  description = "Summary of ECR repositories"
  value = {
    api_url      = aws_ecr_repository.api.repository_url
    training_url = aws_ecr_repository.training.repository_url
    batch_url    = aws_ecr_repository.batch.repository_url
  }
}

# ============================================
# IAM Outputs
# ============================================

output "ec2_training_role_arn" {
  description = "ARN of EC2 training role"
  value       = aws_iam_role.ec2_training_role.arn
}

output "ec2_instance_profile_name" {
  description = "Name of EC2 instance profile"
  value       = aws_iam_instance_profile.ec2_training_profile.name
}

output "ecs_task_role_arn" {
  description = "ARN of ECS task role"
  value       = aws_iam_role.ecs_task_role.arn
}

output "ecs_execution_role_arn" {
  description = "ARN of ECS execution role"
  value       = aws_iam_role.ecs_execution_role.arn
}

output "github_actions_role_arn" {
  description = "ARN of GitHub Actions role"
  value       = aws_iam_role.github_actions_role.arn
}

# ============================================
# VPC Outputs
# ============================================

output "vpc_id" {
  description = "ID of the VPC"
  value       = aws_vpc.main.id
}

output "vpc_cidr" {
  description = "CIDR block of the VPC"
  value       = aws_vpc.main.cidr_block
}

output "public_subnet_ids" {
  description = "IDs of public subnets"
  value       = [aws_subnet.public_1.id, aws_subnet.public_2.id]
}

output "private_subnet_ids" {
  description = "IDs of private subnets"
  value       = [aws_subnet.private_1.id, aws_subnet.private_2.id]
}

output "alb_security_group_id" {
  description = "ID of ALB security group"
  value       = aws_security_group.alb.id
}

output "api_security_group_id" {
  description = "ID of API security group"
  value       = aws_security_group.api.id
}

output "training_security_group_id" {
  description = "ID of training security group"
  value       = aws_security_group.training.id
}

output "nat_gateway_ip" {
  description = "Public IP of NAT Gateway"
  value       = aws_eip.nat.public_ip
}