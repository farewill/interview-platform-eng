variable "aws_region" {
  description = "AWS region for resources"
  type        = string
  default     = "us-east-1"
}

variable "project_name" {
  description = "Name of the project (used for resource naming)"
  type        = string
  default     = "my-project"
}

# LocalStack configuration variables
variable "use_localstack" {
  description = "Whether to use LocalStack instead of real AWS (for local development)"
  type        = bool
  default     = false
}

variable "localstack_endpoint" {
  description = "LocalStack endpoint URL (only used when use_localstack is true)"
  type        = string
  default     = "http://localhost:4566"
}

variable "aws_access_key_id" {
  description = "AWS access key ID (only used when use_localstack is true)"
  type        = string
  default     = "test"
  sensitive   = true
}

variable "aws_secret_access_key" {
  description = "AWS secret access key (only used when use_localstack is true)"
  type        = string
  default     = "test"
  sensitive   = true
}
