# AWS Security Automation with Terraform

Automated security response system that detects suspicious IAM user creation and immediately quarantines them using AWS EventBridge, Lambda, and SNS. Please use this template to make it your own! You can customize it to look for all sorts of events, so long as they match an event pattern from CloudTrail. 

## 🎯 What This Does

This Terraform configuration deploys a complete automated security response system that's fully customizable, but out of the box:

- **Detects** IAM user creation events in real-time via CloudTrail + EventBridge
- **Quarantines** suspicious users automatically by applying a deny-all policy
- **Alerts** your security team via email notifications
- **Logs** all activities for audit and troubleshooting

## 🏗️ Architecture

```
CloudTrail → EventBridge → Lambda Function → IAM Policy + SNS Alert
                                    ↓
                            Quarantine User + Email Alert
```

**Components:**
- **CloudTrail**: Captures IAM API calls
- **EventBridge Rule**: Detects `CreateUser` events
- **Lambda Function**: Automated response handler
- **IAM Policy**: Deny-all quarantine policy
- **SNS Topic**: Email notifications
- **S3 Bucket**: CloudTrail log storage

## 🔧 Prerequisites

- **AWS Account** with appropriate permissions
- **Terraform** installed (v1.0+)
- **AWS CLI** configured with credentials
- **Email access** for notification confirmation

### Required AWS Permissions

Your AWS credentials need these permissions:
- `iam:*` (for creating roles, policies, users)
- `lambda:*` (for Lambda functions)
- `events:*` (for EventBridge rules)
- `sns:*` (for notifications)
- `s3:*` (for CloudTrail bucket)
- `cloudtrail:*` (for audit logging)
- `logs:*` (for CloudWatch logs)

Note: Don't actually use `:*`, you'll want to narrow it down further than that, but those are the involved services.

## 🚀 Quick Start

### 1. Configure

```bash
# Download the configuration
cd aws-security-automation

# Create your variables file
cp terraform.tfvars.example terraform.tfvars
```

### 2. Customize Variables

Edit `terraform.tfvars` with your settings:

```hcl
# Basic Configuration
aws_region = "us-east-1"
project_name = "my-security-automation"
environment = "prod"

# Email Notifications
notification_email = "security@yourcompany.com"

# Log Retention
log_retention_days = 30

# Custom Tags
common_tags = {
  Owner      = "Security Team"
  Department = "IT Security"
  Purpose    = "Threat Response"
}
```

### 3. Deploy Infrastructure

```bash
# Initialize Terraform
terraform init

# Review the deployment plan
terraform plan

# Deploy (takes 2-3 minutes)
terraform apply
```

### 4. Confirm Email Subscription

If you provided an email address:
1. Check your inbox for AWS notification confirmation
2. Click the confirmation link
3. You're now subscribed to security alerts!

## 📋 Configuration Variables

| Variable | Description | Default | Required |
|----------|-------------|---------|----------|
| `aws_region` | AWS region for deployment | `us-east-1` | No |
| `project_name` | Project name for resource naming | `security-automation` | No |
| `environment` | Environment (dev/staging/prod) | `dev` | No |
| `notification_email` | Email for security alerts | `""` (none) | No |
| `log_retention_days` | CloudWatch log retention | `14` | No |
| `common_tags` | Additional resource tags | See example | No |

### Variable Details

**`project_name`**
- Used as prefix for all resource names
- Must contain only lowercase letters, numbers, and hyphens
- Example: `security-automation` creates `security-automation-dev-response` Lambda

**`environment`**
- Separates deployments (dev, staging, prod)
- Allows multiple environments in same account
- Affects resource naming and tagging

**`notification_email`**
- Leave empty (`""`) to skip email notifications
- Must be valid email format
- Requires manual confirmation after deployment

**`log_retention_days`**
- How long to keep CloudWatch logs
- Range: 1-3653 days
- Higher retention = higher costs

## 🧪 Testing Your Deployment

### Automatic Test Command

After deployment, Terraform provides a test command in the output:

```bash
# Run the provided test command (example)
aws lambda invoke --function-name security-automation-dev-attack-sim --region us-east-1 response.json && cat response.json
```

### Manual Testing Steps

**1. Trigger the Attack Simulation**
```bash
# Use the AWS CLI to trigger the test
aws lambda invoke \
  --function-name <your-project>-<environment>-attack-sim \
  --region <your-region> \
  response.json

# Check the response
cat response.json
```

**2. Verify the Response Chain**

Within 5-15 minutes (CloudTrail delay), check:

**a) EventBridge Rule Triggered**
```bash
# Check EventBridge metrics
aws cloudwatch get-metric-statistics \
  --namespace AWS/Events \
  --metric-name MatchedEvents \
  --dimensions Name=RuleName,Value=<your-project>-<environment>-iam-detection \
  --start-time $(date -u -d '1 hour ago' +%Y-%m-%dT%H:%M:%S) \
  --end-time $(date -u +%Y-%m-%dT%H:%M:%S) \
  --period 300 \
  --statistics Sum
```

**b) Lambda Function Executed**
```bash
# Check Lambda logs
aws logs describe-log-streams \
  --log-group-name /aws/lambda/<your-project>-<environment>-response \
  --order-by LastEventTime \
  --descending \
  --max-items 1

# Get latest log events
aws logs get-log-events \
  --log-group-name /aws/lambda/<your-project>-<environment>-response \
  --log-stream-name <stream-name-from-above>
```

**c) User Quarantined**
```bash
# List IAM users to find the test user
aws iam list-users --query 'Users[?contains(UserName, `backup`) || contains(UserName, `admin`) || contains(UserName, `system`)].UserName'

# Check if quarantine policy is attached
aws iam list-attached-user-policies --user-name <suspicious-user-name>

# Check user tags
aws iam list-user-tags --user-name <suspicious-user-name>
```

**d) Email Alert Received**

Check your email for a security alert with:
- Subject: "Security Alert: Suspicious User Creation - [username]"
- Details about the event and automated response
- Next steps for investigation

Note: if you don't receive an email, it's probably because you didn't confirm. SNS requires confirmation for anti-spam.

## 🔍 Verification Checklist

After deployment and testing:

- [ ] All Terraform resources created successfully
- [ ] Email subscription confirmed (if configured)
- [ ] Attack simulation runs without errors
- [ ] EventBridge rule shows matched events
- [ ] Lambda function logs show successful execution
- [ ] Test user is quarantined with deny-all policy
- [ ] Test user has security tags applied
- [ ] Email alert received with correct details
- [ ] CloudTrail is logging IAM events to S3

## ❗ Troubleshooting

1. **Check CloudWatch Logs** first - most issues show up there
2. **Verify IAM permissions** - many failures are permission-related
3. **Test step-by-step** - isolate which component is failing
4. **Check AWS service limits** - ensure you haven't hit quotas

## 🧹 Cleanup

### Remove Test Resources

```bash
# Remove test users created by attack simulation
aws iam list-users --query 'Users[?contains(UserName, `backup`) || contains(UserName, `admin`) || contains(UserName, `system`)].UserName' --output text | \
while read user; do
  # Detach policies first
  aws iam list-attached-user-policies --user-name "$user" --query 'AttachedPolicies[].PolicyArn' --output text | \
  while read policy; do
    aws iam detach-user-policy --user-name "$user" --policy-arn "$policy"
  done
  
  # Delete user
  aws iam delete-user --user-name "$user"
  echo "Deleted user: $user"
done
```

### Destroy Infrastructure

```bash
# Remove all Terraform-managed resources
terraform destroy

# Confirm destruction
# This will:
# - Delete Lambda functions
# - Remove EventBridge rules
# - Delete IAM roles and policies
# - Remove S3 bucket and contents
# - Delete CloudTrail
# - Remove SNS topic and subscriptions
```

### Manual Cleanup (if needed)

If `terraform destroy` fails:

```bash
# List remaining resources
aws resourcegroupstaggingapi get-resources \
  --tag-filters Key=Project,Values=<your-project-name>

# Manually delete specific resource types
aws lambda delete-function --function-name <function-name>
aws events delete-rule --name <rule-name>
aws iam delete-role --role-name <role-name>
```

## 💡 Next Steps

### Production Enhancements

Consider these improvements for production use:

1. **Enhanced Detection**
   - Add more sophisticated user creation analysis
   - Implement allow-lists for legitimate automation
   - Add time-based and geo-location checks

2. **Security Hardening**
   - Enable S3 bucket encryption w/ KMS
   - Implement least-privilege IAM policies

3. **Monitoring & Alerting**
   - Add CloudWatch alarms for failed responses
   - Set up monitoring dashboards

---

**Built with ❤️ by Cybr for the security community**
