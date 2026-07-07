variable "project_name" {
  description = "Nome base utilizado na identificacao dos recursos."
  type        = string
  default     = "ecommerce-psc-avancado"
}

variable "aws_region" {
  description = "Regiao AWS onde os recursos serao provisionados."
  type        = string
  default     = "us-east-1"
}

variable "vpc_cidr" {
  description = "Bloco CIDR da VPC."
  type        = string
  default     = "10.10.0.0/16"

  validation {
    condition     = can(cidrhost(var.vpc_cidr, 0))
    error_message = "O valor de vpc_cidr deve ser um bloco CIDR valido."
  }
}

variable "public_subnet_cidr" {
  description = "Bloco CIDR da subnet publica."
  type        = string
  default     = "10.10.1.0/24"

  validation {
    condition     = can(cidrhost(var.public_subnet_cidr, 0))
    error_message = "O valor de public_subnet_cidr deve ser um bloco CIDR valido."
  }
}

variable "availability_zone" {
  description = "Zona de disponibilidade usada pela subnet publica. Fixada para evitar zonas sem suporte ao t3.micro."
  type        = string
  default     = "us-east-1a"
}

variable "allowed_ssh_cidr" {
  description = "CIDR autorizado para acesso SSH. Recomenda-se usar SEU_IP/32."
  type        = string
  default     = "203.0.113.10/32"

  validation {
    condition     = can(cidrhost(var.allowed_ssh_cidr, 0))
    error_message = "O valor de allowed_ssh_cidr deve ser um bloco CIDR valido."
  }
}

variable "allowed_http_cidr" {
  description = "CIDR autorizado para acesso HTTP a aplicacao."
  type        = string
  default     = "0.0.0.0/0"

  validation {
    condition     = can(cidrhost(var.allowed_http_cidr, 0))
    error_message = "O valor de allowed_http_cidr deve ser um bloco CIDR valido."
  }
}

variable "instance_type" {
  description = "Tipo da instancia EC2 utilizada pelas APIs."
  type        = string
  default     = "t3.micro"
}

variable "key_name" {
  description = "Nome do par de chaves EC2 para acesso SSH. Deixe vazio para nao associar uma chave."
  type        = string
  default     = ""
}
