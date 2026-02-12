"""Example of using the logging system."""

from src.monitoring.logging_config import get_logger, setup_logging

# Set up logging (call once at application start)
setup_logging(log_level="INFO", json_logs=False)

# Get logger for this module
logger = get_logger(__name__)


def process_data():
    """Example function with logging."""
    logger.info("Starting data processing")
    
    try:
        # Simulate processing
        logger.debug("Loading data from S3")
        logger.info("Data loaded successfully", extra={"rows": 1000, "columns": 50})
        
        # Simulate error
        # raise ValueError("Invalid data format")
        
    except Exception as e:
        logger.error(f"Error processing data: {e}", exc_info=True)
        raise
    
    logger.info("Data processing complete")


if __name__ == "__main__":
    process_data()