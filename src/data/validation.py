"""
Data validation using Great Expectations and Pandera.

This module validates data quality and generates reports.
"""

import json
from pathlib import Path
from typing import Dict, Tuple

import pandas as pd
from src.data.schema import RawChurnSchema, get_column_info
from src.monitoring.logging_config import get_logger

logger = get_logger(__name__)


def validate_with_pandera(df: pd.DataFrame) -> Tuple[bool, Dict]:
    """
    Validate DataFrame against schema using Pandera.
    
    Args:
        df: DataFrame to validate
        
    Returns:
        Tuple of (is_valid, validation_results)
    """
    results = {
        "validation_passed": False,
        "errors": [],
        "warnings": [],
        "metrics": {}
    }
    
    try:
        # Validate schema
        validated_df = RawChurnSchema.validate(df, lazy=True)
        
        results["validation_passed"] = True
        results["metrics"]["total_rows"] = len(df)
        results["metrics"]["total_columns"] = len(df.columns)
        
        logger.info(f"✅ Schema validation passed for {len(df):,} rows")
        
    except pa.errors.SchemaErrors as e:
        results["validation_passed"] = False
        results["errors"] = [
            {
                "column": error["column"],
                "check": error["check"],
                "error": str(error["error"])
            }
            for error in e.failure_cases.to_dict("records")
        ]
        
        logger.error(f"❌ Schema validation failed with {len(e.failure_cases)} errors")
        
    return results["validation_passed"], results


def check_data_quality(df: pd.DataFrame) -> Dict:
    """
    Perform comprehensive data quality checks.
    
    Args:
        df: DataFrame to check
        
    Returns:
        Dictionary with quality metrics
    """
    metrics = {}
    
    # Basic statistics
    metrics["total_rows"] = len(df)
    metrics["total_columns"] = len(df.columns)
    
    # Missing values
    missing = df.isnull().sum()
    metrics["missing_values"] = {
        col: int(count) for col, count in missing.items() if count > 0
    }
    metrics["missing_percentage"] = {
        col: round(count / len(df) * 100, 2)
        for col, count in missing.items() if count > 0
    }
    
    # Duplicates
    metrics["duplicate_rows"] = int(df.duplicated().sum())
    metrics["duplicate_customer_ids"] = int(df["customerID"].duplicated().sum())
    
    # Target distribution
    if "Churn" in df.columns:
        churn_dist = df["Churn"].value_counts(normalize=True)
        metrics["churn_rate"] = float(churn_dist.get("Yes", 0))
        metrics["retention_rate"] = float(churn_dist.get("No", 0))
    
    # Numerical columns statistics
    numeric_cols = df.select_dtypes(include=["int64", "float64"]).columns
    metrics["numeric_stats"] = {}
    
    for col in numeric_cols:
        metrics["numeric_stats"][col] = {
            "mean": float(df[col].mean()),
            "median": float(df[col].median()),
            "std": float(df[col].std()),
            "min": float(df[col].min()),
            "max": float(df[col].max()),
        }
    
    # Categorical columns distribution
    categorical_cols = df.select_dtypes(include=["object"]).columns
    metrics["categorical_distribution"] = {}
    
    for col in categorical_cols:
        if col != "customerID":  # Skip ID column
            value_counts = df[col].value_counts()
            metrics["categorical_distribution"][col] = {
                str(k): int(v) for k, v in value_counts.items()
            }
    
    return metrics


def generate_data_quality_report(
    df: pd.DataFrame, 
    output_path: str = "data/metrics/data_quality.json"
) -> Dict:
    """
    Generate comprehensive data quality report.
    
    Args:
        df: DataFrame to analyze
        output_path: Path to save report
        
    Returns:
        Quality report dictionary
    """
    logger.info("🔍 Starting data quality validation...")
    
    # Validate schema
    is_valid, validation_results = validate_with_pandera(df)
    
    # Check data quality
    quality_metrics = check_data_quality(df)
    
    # Combine results
    report = {
        "validation_passed": is_valid,
        "validation_details": validation_results,
        "quality_metrics": quality_metrics,
        "column_descriptions": get_column_info(),
    }
    
    # Save report
    output_path = Path(output_path)
    output_path.parent.mkdir(parents=True, exist_ok=True)
    
    with open(output_path, "w") as f:
        json.dump(report, f, indent=2)
    
    logger.info(f"📊 Data quality report saved to {output_path}")
    
    # Print summary
    print("\n" + "="*60)
    print("DATA QUALITY SUMMARY")
    print("="*60)
    print(f"Total Rows: {quality_metrics['total_rows']:,}")
    print(f"Total Columns: {quality_metrics['total_columns']}")
    print(f"Churn Rate: {quality_metrics.get('churn_rate', 0):.2%}")
    print(f"Duplicate Rows: {quality_metrics['duplicate_rows']}")
    
    if quality_metrics['missing_values']:
        print(f"\n⚠️  Missing Values Found:")
        for col, pct in quality_metrics['missing_percentage'].items():
            print(f"   - {col}: {pct}%")
    else:
        print("\n✅ No missing values")
    
    if is_valid:
        print("\n✅ Schema validation PASSED")
    else:
        print("\n❌ Schema validation FAILED")
        print(f"   Errors: {len(validation_results['errors'])}")
    
    print("="*60 + "\n")
    
    return report


if __name__ == "__main__":
    # Load data
    df = pd.read_csv("data/raw/telco_churn.csv")
    
    # Generate report
    report = generate_data_quality_report(df)