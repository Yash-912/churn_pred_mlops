# ============================================
# IAM Role for EC2 Training Instances
# ============================================

# Trust policy: EC2 can assume this role
resource "aws_iam_role" "ec2_training_role" {
  name = "${var.project_name}-ec2-training-${var.environment}"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = "sts:AssumeRole"
        Effect = "Allow"
        Principal = {
          Service = "ec2.amazonaws.com"
        }
      }
    ]
  })

  tags = {
    Name        = "EC2 Training Role"
    Purpose     = "Allows EC2 instances to run ML training"
    Environment = var.environment
  }
}

# Policy: Read from data buckets
resource "aws_iam_policy" "s3_read_data_policy" {
  name        = "${var.project_name}-s3-read-data-${var.environment}"
  description = "Allow reading from data buckets"

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Action = [
          "s3:GetObject",
          "s3:ListBucket"
        ]
        Resource = [
          aws_s3_bucket.raw_data.arn,
          "${aws_s3_bucket.raw_data.arn}/*",
          aws_s3_bucket.processed_data.arn,
          "${aws_s3_bucket.processed_data.arn}/*"
        ]
      }
    ]
  })
}

# Policy: Write to models bucket
resource "aws_iam_policy" "s3_write_models_policy" {
  name        = "${var.project_name}-s3-write-models-${var.environment}"
  description = "Allow writing trained models"

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Action = [
          "s3:PutObject",
          "s3:GetObject",
          "s3:DeleteObject",
          "s3:ListBucket"
        ]
        Resource = [
          aws_s3_bucket.models.arn,
          "${aws_s3_bucket.models.arn}/*"
        ]
      }
    ]
  })
}

# Policy: Write to MLflow bucket
resource "aws_iam_policy" "s3_write_mlflow_policy" {
  name        = "${var.project_name}-s3-write-mlflow-${var.environment}"
  description = "Allow writing MLflow artifacts"

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Action = [
          "s3:PutObject",
          "s3:GetObject",
          "s3:DeleteObject",
          "s3:ListBucket"
        ]
        Resource = [
          aws_s3_bucket.mlflow_artifacts.arn,
          "${aws_s3_bucket.mlflow_artifacts.arn}/*"
        ]
      }
    ]
  })
}

# Policy: CloudWatch Logs
resource "aws_iam_policy" "cloudwatch_logs_policy" {
  name        = "${var.project_name}-cloudwatch-logs-${var.environment}"
  description = "Allow writing to CloudWatch Logs"

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Action = [
          "logs:CreateLogGroup",
          "logs:CreateLogStream",
          "logs:PutLogEvents",
          "logs:DescribeLogStreams"
        ]
        Resource = "arn:aws:logs:*:*:*"
      }
    ]
  })
}

# Policy: ECR Pull (read Docker images)
resource "aws_iam_policy" "ecr_pull_policy" {
  name        = "${var.project_name}-ecr-pull-${var.environment}"
  description = "Allow pulling images from ECR"

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Action = [
          "ecr:GetDownloadUrlForLayer",
          "ecr:BatchGetImage",
          "ecr:BatchCheckLayerAvailability",
          "ecr:GetAuthorizationToken"
        ]
        Resource = "*"
      }
    ]
  })
}

# Attach policies to EC2 training role
resource "aws_iam_role_policy_attachment" "ec2_s3_read" {
  role       = aws_iam_role.ec2_training_role.name
  policy_arn = aws_iam_policy.s3_read_data_policy.arn
}

resource "aws_iam_role_policy_attachment" "ec2_s3_write_models" {
  role       = aws_iam_role.ec2_training_role.name
  policy_arn = aws_iam_policy.s3_write_models_policy.arn
}

resource "aws_iam_role_policy_attachment" "ec2_s3_write_mlflow" {
  role       = aws_iam_role.ec2_training_role.name
  policy_arn = aws_iam_policy.s3_write_mlflow_policy.arn
}

resource "aws_iam_role_policy_attachment" "ec2_cloudwatch" {
  role       = aws_iam_role.ec2_training_role.name
  policy_arn = aws_iam_policy.cloudwatch_logs_policy.arn
}

resource "aws_iam_role_policy_attachment" "ec2_ecr_pull" {
  role       = aws_iam_role.ec2_training_role.name
  policy_arn = aws_iam_policy.ecr_pull_policy.arn
}

# Instance profile (required for EC2 to use role)
resource "aws_iam_instance_profile" "ec2_training_profile" {
  name = "${var.project_name}-ec2-training-profile-${var.environment}"
  role = aws_iam_role.ec2_training_role.name
}

# ============================================
# IAM Role for ECS API Service
# ============================================

resource "aws_iam_role" "ecs_task_role" {
  name = "${var.project_name}-ecs-task-${var.environment}"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = "sts:AssumeRole"
        Effect = "Allow"
        Principal = {
          Service = "ecs-tasks.amazonaws.com"
        }
      }
    ]
  })

  tags = {
    Name        = "ECS Task Role"
    Purpose     = "Allows ECS tasks to access AWS services"
    Environment = var.environment
  }
}

# Policy: Read models from S3
resource "aws_iam_policy" "s3_read_models_policy" {
  name        = "${var.project_name}-s3-read-models-${var.environment}"
  description = "Allow reading trained models"

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Action = [
          "s3:GetObject",
          "s3:ListBucket"
        ]
        Resource = [
          aws_s3_bucket.models.arn,
          "${aws_s3_bucket.models.arn}/*"
        ]
      }
    ]
  })
}

# Attach policies to ECS task role
resource "aws_iam_role_policy_attachment" "ecs_s3_read_models" {
  role       = aws_iam_role.ecs_task_role.name
  policy_arn = aws_iam_policy.s3_read_models_policy.arn
}

resource "aws_iam_role_policy_attachment" "ecs_cloudwatch" {
  role       = aws_iam_role.ecs_task_role.name
  policy_arn = aws_iam_policy.cloudwatch_logs_policy.arn
}

# ECS Task Execution Role (for pulling images, logging)
resource "aws_iam_role" "ecs_execution_role" {
  name = "${var.project_name}-ecs-execution-${var.environment}"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = "sts:AssumeRole"
        Effect = "Allow"
        Principal = {
          Service = "ecs-tasks.amazonaws.com"
        }
      }
    ]
  })

  tags = {
    Name        = "ECS Execution Role"
    Purpose     = "Allows ECS to pull images and write logs"
    Environment = var.environment
  }
}

# Attach AWS managed policy for ECS task execution
resource "aws_iam_role_policy_attachment" "ecs_execution_policy" {
  role       = aws_iam_role.ecs_execution_role.name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AmazonECSTaskExecutionRolePolicy"
}

# ============================================
# IAM Role for GitHub Actions (CI/CD)
# ============================================

resource "aws_iam_role" "github_actions_role" {
  name = "${var.project_name}-github-actions-${var.environment}"

  # GitHub OIDC provider trust policy
  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Principal = {
          Federated = "arn:aws:iam::${data.aws_caller_identity.current.account_id}:oidc-provider/token.actions.githubusercontent.com"
        }
        Action = "sts:AssumeRoleWithWebIdentity"
        Condition = {
          StringLike = {
            "token.actions.githubusercontent.com:sub" = "repo:${var.github_org}/${var.github_repo}:*"
          }
          StringEquals = {
            "token.actions.githubusercontent.com:aud" = "sts.amazonaws.com"
          }
        }
      }
    ]
  })

  tags = {
    Name        = "GitHub Actions Role"
    Purpose     = "Allows GitHub Actions to deploy"
    Environment = var.environment
  }
}

# Policy: Push to ECR
resource "aws_iam_policy" "ecr_push_policy" {
  name        = "${var.project_name}-ecr-push-${var.environment}"
  description = "Allow pushing images to ECR"

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Action = [
          "ecr:GetAuthorizationToken",
          "ecr:BatchCheckLayerAvailability",
          "ecr:GetDownloadUrlForLayer",
          "ecr:BatchGetImage",
          "ecr:PutImage",
          "ecr:InitiateLayerUpload",
          "ecr:UploadLayerPart",
          "ecr:CompleteLayerUpload"
        ]
        Resource = "*"
      }
    ]
  })
}

# Attach policies to GitHub Actions role
resource "aws_iam_role_policy_attachment" "github_ecr_push" {
  role       = aws_iam_role.github_actions_role.name
  policy_arn = aws_iam_policy.ecr_push_policy.arn
}

# Data source to get current AWS account ID
data "aws_caller_identity" "current" {}