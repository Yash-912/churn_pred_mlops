from pathlib import Path
from typing import Optional

import boto3
import pandas as pd
from configs.config import config
from src.monitoring.logging_config import get_logger

logger = get_logger(__name__)

def load_from_local(file_path:str) -> pd.DataFrame:
    logger.info(f"Loading file to {file_path}")
    df=pd.read_csv(file_path)
    logger.info(f"✅ Loaded {len(df):,} rows, {len(df.columns)} columns")
    
    return df

def load_from_s3(bucket: str, key:str) -> pd.DataFrame:
    logger.info(f"Loading data from s3://{bucket}/{key}")
    s3 = boto3.client("s3",region_name= config.AWS_REGION)
    temp_file = Path(f"/tmp/{Path(key).name}")
    s3.download_file(bucket, key, str(temp_file))
    
    df = pd.read_csv(temp_file)
    temp_file.unlink()
    logger.info(f"Data Downloaded from S3 Bucket to {temp_file}")
    return df 

def save_to_local(df: pd.DataFrame, file_path:str) -> None:
    output_path = Path(file_path)
    output_path.parent.mkdir(parents=True, exist_ok=True)
    df.to_csv(output_path, index=False)
    logger.info(f"💾 Saved {len(df):,} rows to {output_path}")
    
def save_to_s3(df: pd.DataFrame, bucket: str, key:str) -> None:
    logger.info(f"Uploading data to s3://{bucket}/{key}")
    temp_file = Path(f"/tmp/{Path(key).name}")
    df.to_csv(temp_file, index=False)
    
    s3=boto3.client("s3", region_name = config.AWS_REGION)
    s3.upload_file(str(temp_file), bucket, key)
    temp_file.unlink()
    
    logger.info(f"✅ Uploaded {len(df):,} rows to S3")
    
    
    
if __name__ == "__main__":
    # Example: Load from local and upload to S3
    df = load_from_local("data/raw/telco_churn.csv")
    
#     # Upload to S3 (optional)
#     # save_to_s3(df, config.S3_RAW_DATA_BUCKET, "telco_churn.csv")