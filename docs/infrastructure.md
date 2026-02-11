# Infrastructure Architecture

## Overview
This document describes the AWS infrastructure for the Churn Prediction ML system.

## Architecture Diagram
┌─────────────────┐
                                │   Internet      │
                                └────────┬────────┘
                                         │
                                ┌────────▼────────┐
                                │ Application LB  │
                                │ (Public Subnet) │
                                └────────┬────────┘
                                         │
                ┌────────────────────────┼────────────────────────┐
                │                   VPC 10.0.0.0/16               │
                │                                                 │
                │  ┌──────────────┐              ┌─────────────┐ │
                │  │  Public      │              │  Public     │ │
                │  │  Subnet 1    │              │  Subnet 2   │ │
                │  │  10.0.1.0/24 │              │ 10.0.2.0/24 │ │
                │  └──────┬───────┘              └─────────────┘ │
                │         │                                      │
                │  ┌──────▼───────┐              ┌─────────────┐ │
                │  │  NAT         │              │             │ │
                │  │  Gateway     │              │             │ │
                │  └──────┬───────┘              └─────────────┘ │
                │         │                                      │
                │  ┌──────▼───────┐              ┌─────────────┐ │
                │  │  Private     │              │  Private    │ │
                │  │  Subnet 1    │              │  Subnet 2   │ │
                │  │  10.0.10/24  │              │ 10.0.11/24  │ │
                │  │              │              │             │ │
                │  │ ┌──────────┐ │              │ ┌─────────┐ │ │
                │  │ │ API      │ │              │ │Training │ │ │
                │  │ │ Service  │ │              │ │Instance │ │ │
                │  │ └──────────┘ │              │ └─────────┘ │ │
                │  └──────┬───────┘              └─────────────┘ │
                │         │                                      │
                └─────────┼──────────────────────────────────────┘
                          │
                ┌─────────▼───────────┐
                │   S3 Buckets        │
                │ - Raw Data          │
                │ - Processed Data    │
                │ - Models            │
                │ - MLflow Artifacts  │
                └─────────────────────┘

## Components

### Networking
- **VPC**: 10.0.0.0/16 (65,536 IP addresses)
- **Public Subnets**: For load balancers, bastion hosts
- **Private Subnets**: For application containers, training instances
- **NAT Gateway**: Allows private instances to access internet (one-way)
- **Internet Gateway**: Connects VPC to internet

### Storage
- **Raw Data Bucket**: Immutable source data
- **Processed Data Bucket**: Cleaned, feature-engineered data
- **Models Bucket**: Trained ML models
- **MLflow Bucket**: Experiment tracking artifacts

### Container Registry
- **API Repository**: FastAPI application images
- **Training Repository**: ML pipeline images
- **Batch Repository**: Batch processing images

### IAM Roles
- **EC2 Training Role**: Read data, write models, log to CloudWatch
- **ECS Task Role**: Read models, write logs
- **ECS Execution Role**: Pull images, write logs
- **GitHub Actions Role**: Push to ECR, deploy services

### Security
- All S3 buckets encrypted at rest (AES-256)
- Public access blocked on all buckets
- Security groups restrict traffic
- IAM roles follow least privilege
- VPC endpoints for S3 (traffic stays on AWS network)

## Environments

| Environment | VPC CIDR | Use Case | Cost/Month |
|-------------|----------|----------|------------|
| Dev | 10.0.0.0/16 | Development & Testing | ~$50 |
| Staging | 10.1.0.0/16 | Pre-production Testing | ~$150 |
| Production | 10.2.0.0/16 | Live System | ~$500 |

## Cost Breakdown

### Monthly Costs (Dev Environment)
- NAT Gateway: $32/month
- S3 Storage (50GB): $1.15/month
- ECR (10 images): $1/month
- CloudWatch Logs: $5/month
- Data Transfer: $5/month
- **Total**: ~$50/month

### Cost Optimization Tips
1. Delete unused NAT Gateway when not in use (dev)
2. Use S3 lifecycle policies to delete old data
3. Limit ECR image retention
4. Use spot instances for training
5. Set up billing alerts

## Disaster Recovery

### RTO (Recovery Time Objective): 1 hour
### RPO (Recovery Point Objective): 24 hours

**Recovery Steps:**
1. All infrastructure code in Git
2. S3 versioning enabled (can recover deleted files)
3. Run `terraform apply` to rebuild infrastructure
4. Restore data from S3 versioned backups
5. Redeploy containers from ECR

## Monitoring

- CloudWatch Logs for all services
- CloudWatch Alarms for critical metrics
- VPC Flow Logs enabled
- S3 access logging enabled

## Security Best Practices

✅ MFA enabled on root account
✅ IAM users with least privilege
✅ All data encrypted at rest
✅ All data encrypted in transit (HTTPS)
✅ Private subnets for compute
✅ Security groups as firewall
✅ No hardcoded credentials
✅ Secrets in AWS Secrets Manager
✅ Regular security scans of container images

## Terraform State Management

- State stored locally (will move to S3 in Phase 6)
- State contains sensitive data (never commit to Git)
- Use `.gitignore` to exclude state files

## Next Steps

1. Set up remote state backend (S3 + DynamoDB)
2. Enable CloudWatch monitoring
3. Set up CI/CD pipelines
4. Deploy first application