# API Gateway Deployment and Stage
# Manages API Gateway deployment and stage configuration

# Deployment
resource "aws_api_gateway_deployment" "hello_world_api" {
  rest_api_id = aws_api_gateway_rest_api.hello_world_api.id

  triggers = {
    redeployment = sha1(jsonencode([
      aws_api_gateway_rest_api.hello_world_api.root_resource_id,
      aws_api_gateway_resource.proxy.id,
      aws_api_gateway_method.root_any.id,
      aws_api_gateway_method.proxy_any.id,
      aws_api_gateway_integration.root_any.id,
      aws_api_gateway_integration.proxy_any.id,
    ]))
  }

  lifecycle {
    create_before_destroy = true
  }
}

# Stage
resource "aws_api_gateway_stage" "hello_world_api" {
  deployment_id = aws_api_gateway_deployment.hello_world_api.id
  rest_api_id   = aws_api_gateway_rest_api.hello_world_api.id
  stage_name    = "v1"
}

