import json
import logging

logger = logging.getLogger()
logger.setLevel(logging.INFO)

def lambda_handler(event, context):
    logger.info("Full Event: %s", json.dumps(event))

    for record in event.get("Records", []):
        event_name = record['eventName']
        bucket = record['s3']['bucket']['name']
        key = record['s3']['object']['key']

        if event_name.startswith("ObjectCreated"):
            logger.info(f"File uploaded: {key} to {bucket}")

        elif event_name.startswith("ObjectRemoved"):
            logger.info(f"File deleted: {key} from {bucket}")

        else:
            logger.info(f"Other event: {event_name}")

    return {"statusCode": 200, "body": "OK"}
