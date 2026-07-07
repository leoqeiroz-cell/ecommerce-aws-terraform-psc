output "ec2_public_dns" {
  description = "DNS publico da instancia EC2."
  value       = aws_instance.api.public_dns
}

output "ec2_public_ip" {
  description = "IP publico da instancia EC2."
  value       = aws_instance.api.public_ip
}

output "application_url" {
  description = "URL HTTP da aplicacao."
  value       = "http://${aws_instance.api.public_dns}"
}

output "sqs_queue_url" {
  description = "URL da fila SQS de pedidos."
  value       = aws_sqs_queue.orders.url
}

output "lambda_function_name" {
  description = "Nome da funcao Lambda que processa pedidos."
  value       = aws_lambda_function.process_order.function_name
}
