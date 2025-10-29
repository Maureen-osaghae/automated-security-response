import json
import boto3
import random
import string
from datetime import datetime

def lambda_handler(event, context):
    iam = boto3.client('iam')
    
    # Generate random suspicious user names
    suspicious_prefixes = ['admin', 'backup', 'temp', 'service', 'system', 'root']
    random_suffix = ''.join(random.choices(string.ascii_lowercase + string.digits, k=6))
    username = f"{random.choice(suspicious_prefixes)}-{random_suffix}"
    
    try:
        # Create a suspicious user
        response = iam.create_user(
            UserName=username,
            Tags=[
                {
                    'Key': 'Purpose',
                    'Value': 'AttackSimulation'
                },
                {
                    'Key': 'CreatedBy',
                    'Value': 'AttackSimulation'
                },
                {
                    'Key': 'CreatedAt',
                    'Value': datetime.utcnow().isoformat()
                }
            ]
        )
        
        print(f"Successfully created suspicious user: {username}")
        
        return {
            'statusCode': 200,
            'body': json.dumps({
                'message': f'Attack simulation completed successfully',
                'username': username,
                'created_at': datetime.utcnow().isoformat()
            })
        }
        
    except Exception as e:
        print(f"Error creating user: {str(e)}")
        return {
            'statusCode': 500,
            'body': json.dumps({
                'error': str(e)
            })
        }