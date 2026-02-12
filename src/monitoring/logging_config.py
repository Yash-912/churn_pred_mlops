"""
Centralized logging configuration for the churn prediction project.

This module provides structured logging with JSON output for production
and human-readable output for development.
"""

import logging
import logging.config
import sys
from pathlib import Path
from typing import Any, Dict

import json_log_formatter


class CustomJSONFormatter(json_log_formatter.JSONFormatter):
    """Custom JSON formatter with additional fields."""

    def json_record(
        self, message: str, extra: Dict[str, Any], record: logging.LogRecord
    ) -> Dict[str, Any]:
        """Create JSON log record with custom fields."""
        extra["message"] = message
        extra["level"] = record.levelname
        extra["logger"] = record.name
        extra["timestamp"] = self.formatTime(record, self.datefmt)
        extra["module"] = record.module
        extra["function"] = record.funcName
        extra["line"] = record.lineno

        # Add exception info if present
        if record.exc_info:
            extra["exception"] = self.formatException(record.exc_info)

        return extra


def setup_logging(
    log_level: str = "INFO",
    json_logs: bool = False,
    log_file: str = None,
) -> None:
    """
    Set up logging configuration.

    Args:
        log_level: Logging level (DEBUG, INFO, WARNING, ERROR, CRITICAL)
        json_logs: If True, output logs in JSON format
        log_file: Optional file path to write logs
    """
    # Create logs directory if it doesn't exist
    if log_file:
        log_path = Path(log_file)
        log_path.parent.mkdir(parents=True, exist_ok=True)

    # Console handler
    console_handler = logging.StreamHandler(sys.stdout)

    if json_logs:
        # JSON formatter for production
        console_handler.setFormatter(CustomJSONFormatter())
    else:
        # Human-readable formatter for development
        console_formatter = logging.Formatter(
            fmt="%(asctime)s | %(levelname)-8s | %(name)s | %(message)s",
            datefmt="%Y-%m-%d %H:%M:%S",
        )
        console_handler.setFormatter(console_formatter)

    # Root logger configuration
    root_logger = logging.getLogger()
    root_logger.setLevel(getattr(logging, log_level.upper()))
    root_logger.addHandler(console_handler)

    # File handler (if specified)
    if log_file:
        file_handler = logging.FileHandler(log_file)
        if json_logs:
            file_handler.setFormatter(CustomJSONFormatter())
        else:
            file_handler.setFormatter(console_formatter)
        root_logger.addHandler(file_handler)

    # Reduce noise from third-party libraries
    logging.getLogger("boto3").setLevel(logging.WARNING)
    logging.getLogger("botocore").setLevel(logging.WARNING)
    logging.getLogger("urllib3").setLevel(logging.WARNING)
    logging.getLogger("s3transfer").setLevel(logging.WARNING)


def get_logger(name: str) -> logging.Logger:
    """
    Get a logger instance.

    Args:
        name: Name of the logger (usually __name__)

    Returns:
        Logger instance
    """
    return logging.getLogger(name)