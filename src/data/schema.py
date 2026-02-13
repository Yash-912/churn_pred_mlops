"""
Data schema definitions for churn prediction.

This defines the expected structure, types, and constraints for our data.
"""

from typing import Dict, List

import pandera as pa
from pandera.typing import DataFrame, Series


class RawChurnSchema(pa.DataFrameModel):
    """Schema for raw telco churn data."""
    
    # Customer Information
    customerID: Series[str] = pa.Field(unique=True, nullable=False)
    gender: Series[str] = pa.Field(isin=["Male", "Female"])
    SeniorCitizen: Series[int] = pa.Field(isin=[0, 1])
    Partner: Series[str] = pa.Field(isin=["Yes", "No"])
    Dependents: Series[str] = pa.Field(isin=["Yes", "No"])
    
    # Service Information
    tenure: Series[int] = pa.Field(ge=0, le=100)  # 0 to 100 months
    PhoneService: Series[str] = pa.Field(isin=["Yes", "No"])
    MultipleLines: Series[str] = pa.Field(isin=["Yes", "No", "No phone service"])
    InternetService: Series[str] = pa.Field(isin=["DSL", "Fiber optic", "No"])
    OnlineSecurity: Series[str] = pa.Field(isin=["Yes", "No", "No internet service"])
    OnlineBackup: Series[str] = pa.Field(isin=["Yes", "No", "No internet service"])
    DeviceProtection: Series[str] = pa.Field(isin=["Yes", "No", "No internet service"])
    TechSupport: Series[str] = pa.Field(isin=["Yes", "No", "No internet service"])
    StreamingTV: Series[str] = pa.Field(isin=["Yes", "No", "No internet service"])
    StreamingMovies: Series[str] = pa.Field(isin=["Yes", "No", "No internet service"])
    
    # Account Information
    Contract: Series[str] = pa.Field(isin=["Month-to-month", "One year", "Two year"])
    PaperlessBilling: Series[str] = pa.Field(isin=["Yes", "No"])
    PaymentMethod: Series[str] = pa.Field(
        isin=["Electronic check", "Mailed check", "Bank transfer (automatic)", 
              "Credit card (automatic)"]
    )
    MonthlyCharges: Series[float] = pa.Field(ge=0, le=200)
    TotalCharges: Series[object]  # Can be string or float (has missing values)
    
    # Target
    Churn: Series[str] = pa.Field(isin=["Yes", "No"])
    
    class Config:
        """Pandera config."""
        coerce = True  # Coerce types
        strict = False  # Allow extra columns


def get_column_info() -> Dict[str, str]:
    """
    Get column descriptions for documentation.
    
    Returns:
        Dictionary mapping column names to descriptions
    """
    return {
        "customerID": "Unique customer identifier",
        "gender": "Customer gender (Male/Female)",
        "SeniorCitizen": "Whether customer is senior citizen (1/0)",
        "Partner": "Whether customer has partner (Yes/No)",
        "Dependents": "Whether customer has dependents (Yes/No)",
        "tenure": "Number of months customer has stayed",
        "PhoneService": "Whether customer has phone service (Yes/No)",
        "MultipleLines": "Whether customer has multiple lines (Yes/No/No phone service)",
        "InternetService": "Type of internet service (DSL/Fiber optic/No)",
        "OnlineSecurity": "Whether customer has online security (Yes/No/No internet service)",
        "OnlineBackup": "Whether customer has online backup (Yes/No/No internet service)",
        "DeviceProtection": "Whether customer has device protection (Yes/No/No internet service)",
        "TechSupport": "Whether customer has tech support (Yes/No/No internet service)",
        "StreamingTV": "Whether customer has streaming TV (Yes/No/No internet service)",
        "StreamingMovies": "Whether customer has streaming movies (Yes/No/No internet service)",
        "Contract": "Contract term (Month-to-month/One year/Two year)",
        "PaperlessBilling": "Whether customer has paperless billing (Yes/No)",
        "PaymentMethod": "Payment method (Electronic check/Mailed check/Bank transfer/Credit card)",
        "MonthlyCharges": "Monthly charges amount",
        "TotalCharges": "Total charges amount",
        "Churn": "Whether customer churned (Yes/No) - TARGET VARIABLE",
    }