locals {
  # Common tags that will be applied to all resources
  common_tags = merge(var.common_tags, {
    Project     = var.project_name
    Environment = var.environment
    ManagedBy   = "Terraform"
  })
  
  # Naming prefix for consistent resource naming
  name_prefix = "${var.project_name}-${var.environment}"
}