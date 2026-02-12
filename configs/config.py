import os
from pathlib import Path
from typing import Optional

from dotenv import load_dotenv

class Config:
    
    def __init__(self):
        env_path= Path(__file__).parent.parent / "env"
        load_dotenv(dotenv_path=env_path)
        
        self.AWS_REGION: str = os.getenv("AWS_REGION", "us-east-1")
        self.AWS_ACCOUNT_ID: str = os.getenv("AWS_ACCOUNT_ID", "")
        self.S3_RAW_DATA_BUCKET: str = os.getenv("S3_RAW_DATA_BUCKET", "")
        self.S3_PROCESSED_DATA_BUCKET: str = os.getenv("S3_PROCESSED_DATA_BUCKET", "")
        self.S3_MODELS_BUCKET: str = os.getenv("S3_MODELS_BUCKET", "")
        self.S3_MLFLOW_BUCKET: str = os.getenv("S3_MLFLOW_BUCKET", "")

        # ECR
        self.ECR_API_REPO: str = os.getenv("ECR_API_REPO", "")
        self.ECR_TRAINING_REPO: str = os.getenv("ECR_TRAINING_REPO", "")

        # MLflow
        self.MLFLOW_TRACKING_URI: str = os.getenv(
            "MLFLOW_TRACKING_URI", "http://localhost:5000"
        )
        self.MLFLOW_EXPERIMENT_NAME: str = os.getenv(
            "MLFLOW_EXPERIMENT_NAME", "churn-prediction-dev"
        )

        # Model
        self.MODEL_VERSION: str = os.getenv("MODEL_VERSION", "v1.0.0")
        self.PREDICTION_THRESHOLD: float = float(
            os.getenv("PREDICTION_THRESHOLD", "0.5")
        )

        # Logging
        self.LOG_LEVEL: str = os.getenv("LOG_LEVEL", "INFO")
        self.JSON_LOGS: bool = os.getenv("JSON_LOGS", "false").lower() == "true"
        
    def validate(self) -> bool:
        required = ["AWS_REGION",
            "S3_RAW_DATA_BUCKET",
            "S3_PROCESSED_DATA_BUCKET",
            "S3_MODELS_BUCKET"]
        missing=[]
        for key in required:
            if not getattr(self,key):
                missing.append(key)
        
        if missing:
            raise ValueError(f"Missing required configuration: {', '.join(missing)}\n Please set these in your .env file.")
        return True
    
    
config=Config()