output "security_response_function_name" {
  description = "Name of the security response Lambda function"
  value       = aws_lambda_function.security_response.function_name
}

output "attack_simulation_function_name" {
  description = "Name of the attack simulation Lambda function"
  value       = aws_lambda_function.attack_simulation.function_name
}

output "eventbridge_rule_name" {
  description = "Name of the EventBridge rule"
  value       = aws_cloudwatch_event_rule.iam_create_user.name
}

output "cloudtrail_name" {
  description = "Name of the CloudTrail"
  value       = aws_cloudtrail.security_trail.name
}

output "sns_topic_arn" {
  description = "ARN of the security alerts SNS topic"
  value       = aws_sns_topic.security_alerts.arn
}

output "email_subscription_status" {
  description = "Status of email subscription for notifications"
  value       = var.notification_email != "" ? "Email subscription created - check your inbox to confirm" : "No email subscription created (notification_email not provided)"
}

output "test_command" {
  description = "AWS CLI command to test the attack simulation"
  value       = "aws lambda invoke --function-name ${aws_lambda_function.attack_simulation.function_name} --region ${var.aws_region} response.json && cat response.json"
}