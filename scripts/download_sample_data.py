"""
Download sample Telco Customer Churn dataset for the project.
This is for learning purposes - replace with your real data later.
"""

import urllib.request
from pathlib import Path

import pandas as pd


def download_telco_churn_data():
    """Download Telco Customer Churn dataset from Kaggle."""
    
    # URL to sample dataset
    url = "https://raw.githubusercontent.com/IBM/telco-customer-churn-on-icp4d/master/data/Telco-Customer-Churn.csv"
    
    output_path = Path("data/raw/telco_churn.csv")
    output_path.parent.mkdir(parents=True, exist_ok=True)
    
    print(f"📥 Downloading dataset from {url}")
    
    try:
        urllib.request.urlretrieve(url, output_path)
        print(f"✅ Dataset downloaded to {output_path}")
        
        # Verify the data
        df = pd.read_csv(output_path)
        print(f"\n📊 Dataset Info:")
        print(f"   Rows: {len(df):,}")
        print(f"   Columns: {len(df.columns)}")
        print(f"   Churn Rate: {(df['Churn'] == 'Yes').mean():.2%}")
        print(f"\n   Columns: {', '.join(df.columns.tolist())}")
        
        return output_path
        
    except Exception as e:
        print(f"❌ Error downloading data: {e}")
        raise


if __name__ == "__main__":
    download_telco_churn_data()