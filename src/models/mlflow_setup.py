"""MLflow setup and utilities."""

import mlflow
from configs.config import config


def setup_mlflow():
    """Set up MLflow tracking."""
    # Set tracking URI
    mlflow.set_tracking_uri(config.MLFLOW_TRACKING_URI)
    
    # Set experiment
    mlflow.set_experiment(config.MLFLOW_EXPERIMENT_NAME)
    
    # Configure S3 for artifact storage
    mlflow.set_tracking_uri(f"s3://{config.S3_MLFLOW_BUCKET}")
    
    print(f"✅ MLflow configured:")
    print(f"   Tracking URI: {config.MLFLOW_TRACKING_URI}")
    print(f"   Experiment: {config.MLFLOW_EXPERIMENT_NAME}")
    print(f"   S3 Bucket: {config.S3_MLFLOW_BUCKET}")