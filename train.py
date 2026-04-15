import os
import sys
from us_visa.pipline.training_pipeline import TrainPipeline
from us_visa.exception import USvisaException
from us_visa.logger import logging

def main():
    try:
        # Set MLOps artifact directory if not already set
        if "MLOPS_ARTIFACT_DIR" not in os.environ:
            os.environ["MLOPS_ARTIFACT_DIR"] = "artifact/latest"
            
        logging.info("Starting US Visa Training Pipeline")
        train_pipeline = TrainPipeline()
        train_pipeline.run_pipeline()
        logging.info("Training Pipeline Completed successfully")
        
    except Exception as e:
        logging.error(f"Error in Training Pipeline: {str(e)}")
        raise USvisaException(e, sys)

if __name__ == "__main__":
    main()
