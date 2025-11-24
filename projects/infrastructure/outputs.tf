# API Gateway outputs
output "api_gateway_id" {
  description = "The ID of the API Gateway REST API"
  value       = aws_api_gateway_rest_api.hello_world_api.id
}

output "api_gateway_url" {
  description = "The URL of the API Gateway"
  value       = var.use_localstack ? "${var.localstack_endpoint}/restapis/${aws_api_gateway_rest_api.hello_world_api.id}/${aws_api_gateway_stage.hello_world_api.stage_name}/_user_request_" : "https://${aws_api_gateway_rest_api.hello_world_api.id}.execute-api.${var.aws_region}.amazonaws.com/${aws_api_gateway_stage.hello_world_api.stage_name}"
}
