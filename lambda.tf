# Security Response Lambda Function
resource "aws_lambda_function" "security_response" {
  filename         = "security_response.zip"
  function_name    = "${local.name_prefix}-response"
  role            = aws_iam_role.lambda_execution_role.arn
  handler         = "lambda_function.lambda_handler"
  runtime         = "python3.13"
  timeout         = 30

  environment {
    variables = {
      SNS_TOPIC_ARN = aws_sns_topic.security_alerts.arn
      PROJECT_NAME  = var.project_name
      ENVIRONMENT   = var.environment
    }
  }

  depends_on = [
    aws_iam_role_policy_attachment.lambda_basic_execution,
    aws_cloudwatch_log_group.lambda_logs,
    data.archive_file.security_response_zip
  ]
}

# Lambda function code archive
data "archive_file" "security_response_zip" {
  type        = "zip"
  source_file = "lambda_function.py"
  output_path = "security_response.zip"
}

# CloudWatch Log Group
resource "aws_cloudwatch_log_group" "lambda_logs" {
  name              = "/aws/lambda/${local.name_prefix}-response"

  tags = local.common_tags
  retention_in_days = var.log_retention_days
}

# Attack Simulation Lambda Function
resource "aws_lambda_function" "attack_simulation" {
  filename         = "attack_simulation.zip"
  function_name    = "${local.name_prefix}-attack-sim"
  role            = aws_iam_role.attack_simulation_role.arn
  handler         = "attack_simulation.lambda_handler"
  runtime         = "python3.13"
  timeout         = 30

  depends_on = [
    aws_iam_role_policy_attachment.attack_simulation_basic_execution,
    aws_cloudwatch_log_group.attack_simulation_logs,
    data.archive_file.attack_simulation_zip
  ]
}

# Attack simulation function code archive
data "archive_file" "attack_simulation_zip" {
  type        = "zip"
  source_file = "attack_simulation.py"
  output_path = "attack_simulation.zip"
}

# CloudWatch Log Group for attack simulation
resource "aws_cloudwatch_log_group" "attack_simulation_logs" {
  name              = "/aws/lambda/${local.name_prefix}-attack-sim"

  tags = local.common_tags
  retention_in_days = var.log_retention_days
}