"""Test MLflow setup."""

import sys
from pathlib import Path

# Add project root to Python path
project_root = Path(__file__).parent.parent
sys.path.insert(0, str(project_root))

import mlflow
from configs.config import config

# Set up tracking
mlflow.set_experiment("test-experiment")

# Start a run
with mlflow.start_run(run_name="test-run"):
    # Log parameters
    mlflow.log_param("learning_rate", 0.01)
    mlflow.log_param("batch_size", 32)
    
    # Log metrics
    mlflow.log_metric("accuracy", 0.95)
    mlflow.log_metric("loss", 0.05)
    
    # Log tags
    mlflow.set_tag("model_type", "test")
    
    print("✅ MLflow test run logged successfully!")
    print(f"Run ID: {mlflow.active_run().info.run_id}")

# View runs
print("\nTo view experiments, run:")
print("mlflow ui")
print("Then open http://localhost:5000")
