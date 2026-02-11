# S3 Bucket for Raw Data
resource "aws_s3_bucket" "raw_data" {
  # Bucket names must be globally unique across ALL AWS
  # That's why we include owner_name
  bucket = "${var.project_name}-raw-data-${var.environment}-${var.owner_name}"

  # Prevent accidental deletion
  # In dev, you might want this false for easy cleanup
  force_destroy = var.environment == "dev" ? true : false

  tags = {
    Name        = "Raw Data Storage"
    Description = "Stores raw customer data for churn prediction"
  }
}

# Enable versioning (keep history of all changes)
resource "aws_s3_bucket_versioning" "raw_data_versioning" {
  bucket = aws_s3_bucket.raw_data.id

  versioning_configuration {
    status = "Enabled"
  }
}

# Enable encryption (security best practice)
resource "aws_s3_bucket_server_side_encryption_configuration" "raw_data_encryption" {
  bucket = aws_s3_bucket.raw_data.id

  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = "AES256" # AWS managed encryption
    }
  }
}

# Block all public access (CRITICAL for data security)
resource "aws_s3_bucket_public_access_block" "raw_data_public_access" {
  bucket = aws_s3_bucket.raw_data.id

  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

# S3 Bucket for Processed Data
resource "aws_s3_bucket" "processed_data" {
  bucket        = "${var.project_name}-processed-data-${var.environment}-${var.owner_name}"
  force_destroy = var.environment == "dev" ? true : false

  tags = {
    Name        = "Processed Data Storage"
    Description = "Stores cleaned and processed data"
  }
}

# Apply same security settings to processed bucket
resource "aws_s3_bucket_versioning" "processed_data_versioning" {
  bucket = aws_s3_bucket.processed_data.id

  versioning_configuration {
    status = "Enabled"
  }
}

resource "aws_s3_bucket_server_side_encryption_configuration" "processed_data_encryption" {
  bucket = aws_s3_bucket.processed_data.id

  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = "AES256"
    }
  }
}

resource "aws_s3_bucket_public_access_block" "processed_data_public_access" {
  bucket = aws_s3_bucket.processed_data.id

  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

# S3 Bucket for ML Models
resource "aws_s3_bucket" "models" {
  bucket        = "${var.project_name}-models-${var.environment}-${var.owner_name}"
  force_destroy = var.environment == "dev" ? true : false

  tags = {
    Name        = "ML Models Storage"
    Description = "Stores trained machine learning models"
  }
}

resource "aws_s3_bucket_versioning" "models_versioning" {
  bucket = aws_s3_bucket.models.id

  versioning_configuration {
    status = "Enabled"
  }
}

resource "aws_s3_bucket_server_side_encryption_configuration" "models_encryption" {
  bucket = aws_s3_bucket.models.id

  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = "AES256"
    }
  }
}

resource "aws_s3_bucket_public_access_block" "models_public_access" {
  bucket = aws_s3_bucket.models.id

  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

# S3 Bucket for MLflow Artifacts
resource "aws_s3_bucket" "mlflow_artifacts" {
  bucket        = "${var.project_name}-mlflow-${var.environment}-${var.owner_name}"
  force_destroy = var.environment == "dev" ? true : false

  tags = {
    Name        = "MLflow Artifacts"
    Description = "Stores MLflow experiment tracking artifacts"
  }
}

resource "aws_s3_bucket_versioning" "mlflow_versioning" {
  bucket = aws_s3_bucket.mlflow_artifacts.id

  versioning_configuration {
    status = "Enabled"
  }
}

resource "aws_s3_bucket_server_side_encryption_configuration" "mlflow_encryption" {
  bucket = aws_s3_bucket.mlflow_artifacts.id

  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = "AES256"
    }
  }
}

resource "aws_s3_bucket_public_access_block" "mlflow_public_access" {
  bucket = aws_s3_bucket.mlflow_artifacts.id

  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

# Lifecycle policy for raw data bucket
resource "aws_s3_bucket_lifecycle_configuration" "raw_data_lifecycle" {
  bucket = aws_s3_bucket.raw_data.id

  rule {
    id     = "delete-old-data"
    status = "Enabled"

    # Delete files older than 90 days
    expiration {
      days = 90
    }

    # Delete old versions after 30 days
    noncurrent_version_expiration {
      noncurrent_days = 30
    }
  }
}