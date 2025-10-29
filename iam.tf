# Lambda Execution Role for Security Response Function
resource "aws_iam_role" "lambda_execution_role" {
  name = "${local.name_prefix}-lambda-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = "sts:AssumeRole"
        Effect = "Allow"
        Principal = {
          Service = "lambda.amazonaws.com"
        }
      }
    ]
  })

  tags = local.common_tags
}

# Basic execution policy for Lambda
resource "aws_iam_role_policy_attachment" "lambda_basic_execution" {
  policy_arn = "arn:aws:iam::aws:policy/service-role/AWSLambdaBasicExecutionRole"
  role       = aws_iam_role.lambda_execution_role.name
}

# Managed quarantine policy for suspicious users
resource "aws_iam_policy" "automated_security_quarantine" {
  name        = "${local.name_prefix}-quarantine-policy"
  path        = "/"
  description = "Deny all policy for quarantining suspicious users"

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid    = "AutomatedSecurityQuarantine"
        Effect = "Deny"
        Action = "*"
        Resource = "*"
      }
    ]
  })

  tags = local.common_tags
}

# Custom policy for security response Lambda
resource "aws_iam_role_policy" "lambda_security_policy" {
  name = "${var.project_name}-${var.environment}-lambda-policy"
  role = aws_iam_role.lambda_execution_role.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Action = [
          "iam:AttachUserPolicy",
          "iam:TagUser",
          "iam:GetUser",
          "iam:ListUserTags",
          "sts:GetCallerIdentity"
        ]
        Resource = "*"
      },
      {
        Effect = "Allow"
        Action = [
          "sns:Publish"
        ]
        Resource = "*"
      },
      {
        Effect = "Allow"
        Action = [
          "logs:CreateLogGroup",
          "logs:CreateLogStream",
          "logs:PutLogEvents"
        ]
        Resource = "arn:aws:logs:*:*:*"
      }
    ]
  })
}

# Lambda Execution Role for Attack Simulation Function
resource "aws_iam_role" "attack_simulation_role" {
  name = "${local.name_prefix}-attack-sim-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = "sts:AssumeRole"
        Effect = "Allow"
        Principal = {
          Service = "lambda.amazonaws.com"
        }
      }
    ]
  })

  tags = local.common_tags
}

# Basic execution policy for attack simulation Lambda
resource "aws_iam_role_policy_attachment" "attack_simulation_basic_execution" {
  policy_arn = "arn:aws:iam::aws:policy/service-role/AWSLambdaBasicExecutionRole"
  role       = aws_iam_role.attack_simulation_role.name
}

# Custom policy for attack simulation Lambda
resource "aws_iam_role_policy" "attack_simulation_policy" {
  name = "${var.project_name}-${var.environment}-attack-sim-policy"
  role = aws_iam_role.attack_simulation_role.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Action = [
          "iam:CreateUser",
          "iam:TagUser",
          "iam:DeleteUser",
          "iam:ListUsers"
        ]
        Resource = "*"
      },
      {
        Effect = "Allow"
        Action = [
          "logs:CreateLogGroup",
          "logs:CreateLogStream",
          "logs:PutLogEvents"
        ]
        Resource = "arn:aws:logs:*:*:*"
      }
    ]
  })
}