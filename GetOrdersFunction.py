# GetOrdersFunction (updated) - Python 3.14/3.11
import boto3
import json
from decimal import Decimal
from datetime import datetime

dynamodb = boto3.resource('dynamodb')
table = dynamodb.Table('ProductOrders')

# Convert DynamoDB Decimal -> int/float
def convert_decimal(obj):
    if isinstance(obj, list):
        return [convert_decimal(i) for i in obj]
    if isinstance(obj, dict):
        return {k: convert_decimal(v) for k, v in obj.items()}
    if isinstance(obj, Decimal):
        if obj % 1 == 0:
            return int(obj)
        return float(obj)
    return obj

def parse_date(s):
    try:
        return datetime.fromisoformat(s)
    except Exception:
        return None

def lambda_handler(event, context):
    # Extract query params (API Gateway: event.get('queryStringParameters'))
    qs = event.get("queryStringParameters") or {}
    q = qs.get("q")                  # full-text q: searches customerName or productName
    category = qs.get("category")    # exact match
    date_from = qs.get("from")       # ISO date string inclusive
    date_to = qs.get("to")           # ISO date string inclusive

    # Get all items (scan). For large tables we'll change to paginated query.
    response = table.scan()
    items = response.get("Items", [])
    items = convert_decimal(items)

    # Filter items in memory
    filtered = []
    df = parse_date(date_from) if date_from else None
    dt = parse_date(date_to) if date_to else None

    for it in items:
        ok = True

        if q:
            qlow = q.lower()
            name = (it.get("customerName") or "").lower()
            pname = (it.get("productName") or "").lower()
            if qlow not in name and qlow not in pname:
                ok = False

        if category:
            if (it.get("category") or "").lower() != category.lower():
                ok = False

        if df or dt:
            od = it.get("orderDate")
            if not od:
                ok = False
            else:
                try:
                    odt = datetime.fromisoformat(od)
                    if df and odt < df:
                        ok = False
                    if dt and odt > dt:
                        ok = False
                except Exception:
                    ok = False

        if ok:
            filtered.append(it)

    # Sort by orderDate newest first
    filtered.sort(key=lambda x: x.get("orderDate", ""), reverse=True)

    return {
        "statusCode": 200,
        "headers": {
            "Access-Control-Allow-Origin": "*",
            "Access-Control-Allow-Headers": "*"
        },
        "body": json.dumps(filtered)
    }
