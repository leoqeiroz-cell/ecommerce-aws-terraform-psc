# Pacote ZIP gerado localmente para publicar o codigo da Lambda.
data "archive_file" "lambda_package" {
  type        = "zip"
  source_file = "${path.module}/../apps/lambda/process_order.py"
  output_path = "${path.module}/process_order.zip"
}

resource "aws_lambda_function" "process_order" {
  function_name    = "${var.project_name}-process-order"
  role             = aws_iam_role.lambda.arn
  handler          = "process_order.handler"
  runtime          = "python3.12"
  filename         = data.archive_file.lambda_package.output_path
  source_code_hash = data.archive_file.lambda_package.output_base64sha256
  timeout          = 30

  tags = {
    Name = "${var.project_name}-process-order"
  }
}

resource "aws_lambda_event_source_mapping" "orders" {
  event_source_arn = aws_sqs_queue.orders.arn
  function_name    = aws_lambda_function.process_order.arn
  batch_size       = 1
  enabled          = true
}
