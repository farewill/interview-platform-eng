# Terraform Environment Variables

This directory contains environment-specific Terraform variable files (`.tfvars`).

## Files

- `localstack.tfvars` - Pre-configured variables for LocalStack development environment

## Usage

These variable files are automatically used by the setup scripts. You can also use them manually:

```bash
# Apply with LocalStack variables
terraform apply -var-file="env/localstack.tfvars"

# Plan with LocalStack variables
terraform plan -var-file="env/localstack.tfvars"
```

## Customization

If you need to customize variables for your local setup, you can:

1. Edit the `localstack.tfvars` file directly
2. Create a new `.tfvars` file for your specific environment
3. Override specific variables using `-var` flags

**Note**: The `localstack.tfvars` file contains sensible defaults for local development. The `api_endpoint_url` may need to be updated to match your local API endpoint.

