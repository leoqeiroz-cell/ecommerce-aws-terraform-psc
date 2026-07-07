# Fila obrigatoria da atividade, usada para desacoplar pedidos e processamento.
resource "aws_sqs_queue" "orders" {
  name                       = "pedidos-a-processar"
  visibility_timeout_seconds = 60
  message_retention_seconds  = 345600

  tags = {
    Name = "pedidos-a-processar"
  }
}
