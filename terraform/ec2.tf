# AMI oficial do Amazon Linux 2023 obtida via parametro publico da AWS.
data "aws_ssm_parameter" "amazon_linux_2023" {
  name = "/aws/service/ami-amazon-linux-latest/al2023-ami-kernel-default-x86_64"
}

locals {
  # O codigo da API e injetado no user_data para automatizar a EC2.
  api_source = file("${path.module}/../apps/ec2-api/app.py")
}

resource "aws_instance" "api" {
  ami                         = data.aws_ssm_parameter.amazon_linux_2023.value
  instance_type               = var.instance_type
  subnet_id                   = aws_subnet.public.id
  vpc_security_group_ids      = [aws_security_group.ec2.id]
  associate_public_ip_address = true
  iam_instance_profile        = aws_iam_instance_profile.ec2.name
  key_name                    = var.key_name != "" ? var.key_name : null

  user_data = templatefile("${path.module}/scripts/user_data.sh.tftpl", {
    app_code      = local.api_source
    aws_region    = var.aws_region
    sqs_queue_url = aws_sqs_queue.orders.url
  })

  tags = {
    Name = "${var.project_name}-api-ec2"
  }

  depends_on = [
    aws_iam_role_policy_attachment.ec2_sqs
  ]
}
