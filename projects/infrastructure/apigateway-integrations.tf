# API Gateway Integrations
# Defines backend integrations for each method

# Integration for root ANY method
resource "aws_api_gateway_integration" "root_any" {
  rest_api_id = aws_api_gateway_rest_api.hello_world_api.id
  resource_id = aws_api_gateway_rest_api.hello_world_api.root_resource_id
  http_method = aws_api_gateway_method.root_any.http_method

  integration_http_method = "ANY"
  type                    = "HTTP_PROXY"
  uri                     = "http://hello-world-api:3000/"
  passthrough_behavior    = "WHEN_NO_MATCH"
}

# Integration for proxy ANY method
resource "aws_api_gateway_integration" "proxy_any" {
  rest_api_id = aws_api_gateway_rest_api.hello_world_api.id
  resource_id = aws_api_gateway_resource.proxy.id
  http_method = aws_api_gateway_method.proxy_any.http_method

  integration_http_method = "ANY"
  type                    = "HTTP_PROXY"
  uri                     = "http://hello-world-api:3000/{proxy}"
  passthrough_behavior    = "WHEN_NO_MATCH"

  request_parameters = {
    "integration.request.path.proxy" = "method.request.path.proxy"
  }
}

# Note: For HTTP_PROXY integrations, method responses and integration responses
# are not required as the response is passed through directly from the backend.
# The backend response (status code, headers, body) is returned as-is to the client.

