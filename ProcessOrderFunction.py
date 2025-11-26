import json
import boto3
import uuid
from datetime import datetime

dynamodb = boto3.resource('dynamodb')
table = dynamodb.Table('ProductOrders')

def lambda_handler(event, context):
    print("EVENT:", event)   # LOG 1

    for record in event['Records']:
        message_body = json.loads(record['body'])
        print("RECEIVED:", message_body)   # LOG 2

        item = {
            "orderId": str(uuid.uuid4()),
            "orderDate": datetime.now().isoformat(),
            "customerName": message_body.get("customerName"),
            "customerPhone": message_body.get("customerPhone"),
            "productName": message_body.get("productName"),
            "category": message_body.get("category"),
            "description": message_body.get("description"),
            "quantity": int(message_body.get("quantity", 0)),
            "price": int(message_body.get("price", 0)),
            "totalAmount": int(message_body.get("totalAmount", 0))
        }

        print("SAVING:", item)   # LOG 3

        table.put_item(Item=item)

    return {"statusCode": 200, "body": "Processed"}
