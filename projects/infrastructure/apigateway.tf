# API Gateway REST API for hello-world-api
# This API Gateway proxies all traffic to the hello-world-api Docker container
resource "aws_api_gateway_rest_api" "hello_world_api" {
  name        = "${var.project_name}-api"
  description = "API Gateway for hello-world-api service"

  endpoint_configuration {
    types = ["REGIONAL"]
  }

  tags = {
    Name        = "${var.project_name}-api"
    Environment = var.use_localstack ? "local" : "production"
  }
}

# Proxy resource ({proxy+}) to catch all paths
# Note: We use the built-in root resource (root_resource_id) directly for root path methods
resource "aws_api_gateway_resource" "proxy" {
  rest_api_id = aws_api_gateway_rest_api.hello_world_api.id
  parent_id   = aws_api_gateway_rest_api.hello_world_api.root_resource_id
  path_part   = "{proxy+}"
}
