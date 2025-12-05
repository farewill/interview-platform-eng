# API Gateway Methods
# Defines HTTP methods for root and proxy resources

# Method for root resource - ANY (catches all HTTP methods for root path)
resource "aws_api_gateway_method" "root_any" {
  rest_api_id   = aws_api_gateway_rest_api.hello_world_api.id
  resource_id   = aws_api_gateway_rest_api.hello_world_api.root_resource_id
  http_method   = "ANY"
  authorization = "NONE"
}

# Method for proxy resource - ANY (catches all HTTP methods for all other paths)
resource "aws_api_gateway_method" "proxy_any" {
  rest_api_id   = aws_api_gateway_rest_api.hello_world_api.id
  resource_id   = aws_api_gateway_resource.proxy.id
  http_method   = "ANY"
  authorization = "NONE"

  request_parameters = {
    "method.request.path.proxy" = true
  }
}

