terraform {
  required_version = ">= 1.0"

  backend "pg" {
    conn_str = "postgres://postgres:postgres@localhost:5433/hello_world_db?sslmode=disable"
    schema_name = "terraform_remote_state"
  }

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
    null = {
      source  = "hashicorp/null"
      version = "~> 3.0"
    }
  }
}

provider "aws" {
  region = var.aws_region

  # LocalStack-specific configuration (only applied when use_localstack is true)
  # When use_localstack is true, you should also set:
  # export AWS_ENDPOINT_URL=http://localhost:4566
  # This will automatically configure all service endpoints for LocalStack

  # Skip validations when using LocalStack
  skip_credentials_validation = var.use_localstack
  skip_metadata_api_check     = var.use_localstack
  skip_region_validation      = var.use_localstack
  skip_requesting_account_id  = var.use_localstack

  # Use test credentials for LocalStack if provided
  access_key = var.aws_access_key_id
  secret_key = var.aws_secret_access_key

  # Configure endpoints for LocalStack
  # All AWS services used by this Terraform configuration must be configured
  # to point to LocalStack when use_localstack is true
  dynamic "endpoints" {
    for_each = var.use_localstack ? [1] : []
    content {
      ec2          = var.localstack_endpoint
      ecs          = var.localstack_endpoint
      ecr          = var.localstack_endpoint
      iam          = var.localstack_endpoint
      elb          = var.localstack_endpoint
      elbv2        = var.localstack_endpoint
      logs         = var.localstack_endpoint
      s3           = var.localstack_endpoint
      lambda       = var.localstack_endpoint
      codebuild    = var.localstack_endpoint
      codepipeline = var.localstack_endpoint
      sts          = var.localstack_endpoint
      apigateway   = var.localstack_endpoint
    }
  }
}

