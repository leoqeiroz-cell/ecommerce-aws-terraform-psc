# Solução de E-commerce na AWS com Terraform

## 1. Apresentação do projeto

Este projeto implementa uma infraestrutura de e-commerce na AWS utilizando Infraestrutura como Código (IaC) com Terraform. A solução foi estruturada para simular uma arquitetura moderna baseada em microsserviços, com uma instância EC2 executando duas APIs simples e um fluxo assíncrono de pedidos por meio do Amazon SQS e AWS Lambda.

O objetivo central é demonstrar, de forma prática e organizada, a criação automatizada de recursos de rede, segurança, computação, mensageria e serverless, mantendo separação de responsabilidades e boas práticas de infraestrutura em nuvem.

## 2. Arquitetura da solução

Fluxo principal:

```text
Usuario -> API na EC2 -> Amazon SQS -> AWS Lambda -> CloudWatch Logs
```

```mermaid
flowchart LR
    U[Usuario] --> EC2[EC2 - APIs Flask]
    EC2 --> P[API de Produtos]
    EC2 --> O[API de Pedidos]
    O --> SQS[SQS - pedidos-a-processar]
    SQS --> L[Lambda - process-order]
    L --> CW[CloudWatch Logs]
```

Componentes provisionados:

| Camada | Recurso AWS | Finalidade |
| --- | --- | --- |
| Rede | VPC, Subnet Pública, Internet Gateway e Route Table | Disponibilizar conectividade pública controlada para a instância EC2. |
| Segurança | Security Group | Permitir acesso HTTP para a aplicação e SSH para administração, conforme variáveis do Terraform. |
| Computação | Amazon EC2 com Amazon Linux 2023 | Hospedar as APIs de Produtos e Pedidos em uma AMI atual, estável e disponível na região utilizada. |
| Mensageria | Amazon SQS | Receber mensagens de pedidos para processamento assíncrono. |
| Serverless | AWS Lambda | Processar eventos recebidos da fila SQS. |
| Observabilidade | Amazon CloudWatch Logs | Registrar automaticamente a execução da Lambda. |
| Permissões | IAM Roles e Policies | Autorizar a EC2 a enviar mensagens ao SQS e a Lambda a consumir a fila e escrever logs. |

### Observação sobre a AMI da EC2

A instância EC2 foi provisionada com Amazon Linux 2023. Essa escolha foi feita por ser uma imagem oficial da AWS, atual, compatível com o tipo de instância utilizado e disponível na região `us-east-1` no momento da validação. O uso do Amazon Linux 2023 também evita dependência de AMIs antigas ou indisponíveis, tornando a execução mais reproduzível para avaliação.

## 3. Estrutura do repositório

```text
.
|-- apps/
|   |-- ec2-api/
|   |   |-- app.py
|   |   `-- requirements.txt
|   `-- lambda/
|       `-- process_order.py
|-- terraform/
|   |-- ec2.tf
|   |-- iam.tf
|   |-- lambda.tf
|   |-- outputs.tf
|   |-- provider.tf
|   |-- security.tf
|   |-- sqs.tf
|   |-- variables.tf
|   |-- vpc.tf
|   |-- terraform.tfvars.example
|   `-- scripts/
|       `-- user_data.sh.tftpl
|-- evidencias/
|   `-- prints de validação da execução real na AWS
|-- relatorios/
|   `-- Relatorio_Final_PSC_Avancado_Ecommerce_AWS.docx
`-- README.md
```

## 3.1 Relatório final e evidências

A entrega documentada está concentrada em dois pontos:

- `relatorios/Relatorio_Final_PSC_Avancado_Ecommerce_AWS.docx`: relatório técnico final, com explicação profissional da arquitetura, execução, validações, correções realizadas e conclusão.
- `evidencias/`: conjunto de prints numerados que comprovam instalação, inicialização do Terraform, validação, plano, aplicação, execução da API, envio de pedido, consulta ao SQS, log da Lambda no CloudWatch, destruição dos recursos e desativação da chave IAM.

## 4. Pré-requisitos

Antes da execução, é necessário ter:

- Conta AWS ativa.
- AWS CLI configurado com credenciais válidas.
- Terraform instalado.
- Par de chaves EC2 existente, caso deseje acessar a instância por SSH.

Valide as credenciais com:

```bash
aws sts get-caller-identity
```

## 5. Configuração das variáveis

Entre na pasta do Terraform:

```bash
cd terraform
```

Crie o arquivo de variaveis a partir do exemplo:

```bash
cp terraform.tfvars.example terraform.tfvars
```

Edite os valores conforme o ambiente:

```hcl
project_name       = "ecommerce-psc-avancado"
aws_region         = "us-east-1"
vpc_cidr           = "10.10.0.0/16"
public_subnet_cidr = "10.10.1.0/24"
allowed_ssh_cidr   = "203.0.113.10/32"
key_name           = ""
```

Para descobrir seu IP público:

```bash
curl https://checkip.amazonaws.com
```

Substitua `203.0.113.10/32` pelo seu IP público no formato `SEU_IP/32`. Caso deseje acessar a EC2 por SSH, informe em `key_name` o nome de um par de chaves já existente na AWS.

## 6. Execução do Terraform

Inicialize o Terraform:

```bash
terraform init
```

Valide a configuração:

```bash
terraform validate
```

Visualize o plano de criação:

```bash
terraform plan -out=tfplan
```

Crie a infraestrutura:

```bash
terraform apply tfplan
```

Ao final, o Terraform exibirá as saídas principais, incluindo o DNS público da EC2, o endpoint HTTP da aplicação, a URL da fila SQS e o nome da função Lambda.

A AMI da EC2 foi buscada dinamicamente pelo Terraform entre as imagens oficiais do Amazon Linux 2023. Essa abordagem foi adotada por disponibilidade e compatibilidade atuais, evitando fixar uma AMI antiga que poderia não existir mais ou não estar disponível para a conta/região no momento da correção.

## 7. Como acessar a aplicação na EC2

A API fica disponível pela porta HTTP 80:

```bash
curl http://DNS_PUBLICO_DA_EC2/health
```

Também é possível usar o padrão versionado:

```bash
curl http://DNS_PUBLICO_DA_EC2/api/v1/health
```

Resposta esperada:

```json
{
  "service": "ecommerce-api",
  "status": "ok"
}
```

Listar produtos:

```bash
curl http://DNS_PUBLICO_DA_EC2/produtos
```

Criar pedido:

```bash
curl -X POST http://DNS_PUBLICO_DA_EC2/pedidos \
  -H "Content-Type: application/json" \
  -d '{"cliente":"Aluno PSC","produto_id":1,"quantidade":2}'
```

As mesmas chamadas podem ser feitas pelo Hoppscotch, Postman ou Insomnia, informando o DNS público da EC2 e selecionando o método HTTP adequado.

Resposta esperada:

```json
{
  "message": "Pedido recebido e enviado para processamento.",
  "pedido": {
    "cliente": "Aluno PSC",
    "produto_id": 1,
    "quantidade": 2,
    "status": "recebido"
  }
}
```

## 8. Como testar o fluxo de pedidos

1. Envie um pedido para a rota `/pedidos`.
2. Verifique a chegada da mensagem na fila SQS `pedidos-a-processar`.
3. Confirme a invocação automática da Lambda pelo gatilho SQS.
4. Consulte o CloudWatch Logs para visualizar o registro do pedido processado.

Comandos úteis:

```bash
aws sqs get-queue-attributes \
  --queue-url URL_DA_FILA \
  --attribute-names ApproximateNumberOfMessages ApproximateNumberOfMessagesNotVisible
```

```bash
aws logs describe-log-groups \
  --log-group-name-prefix /aws/lambda/ecommerce-psc-avancado
```

```bash
aws logs tail /aws/lambda/ecommerce-psc-avancado-process-order \
  --follow
```

## 9. Evidências da execução

As evidências abaixo foram coletadas após a execução real do Terraform e dos testes da aplicação na AWS.

### 9.1 Saída do `terraform apply`

O provisionamento foi concluído com sucesso após a correção da zona de disponibilidade da EC2:

```text
Apply complete! Resources: 1 added, 0 changed, 1 destroyed.

application_url      = "http://ec2-100-56-242-8.compute-1.amazonaws.com"
ec2_public_dns       = "ec2-100-56-242-8.compute-1.amazonaws.com"
ec2_public_ip        = "100.56.242.8"
lambda_function_name = "ecommerce-psc-avancado-process-order"
sqs_queue_url        = "https://sqs.us-east-1.amazonaws.com/661075516368/pedidos-a-processar"
```

### 9.2 EC2 com a aplicação rodando

Consulta da instância EC2 criada pelo Terraform:

```text
InstanceId            State     PublicIpAddress    PublicDnsName
i-0a40033e4ce7792c7   running   100.56.242.8      ec2-100-56-242-8.compute-1.amazonaws.com
```

Teste do endpoint de saúde:

```powershell
curl.exe http://ec2-100-56-242-8.compute-1.amazonaws.com/api/v1/health
```

Resposta:

```json
{"service":"ecommerce-api","status":"ok"}
```

Teste da API de Produtos:

```powershell
curl.exe http://ec2-100-56-242-8.compute-1.amazonaws.com/api/v1/produtos
```

Resposta resumida:

```json
{
  "produtos": [
    {"id": 1, "nome": "Notebook CloudBook Pro", "categoria": "Informatica", "preco": 4299.9},
    {"id": 2, "nome": "Headset DevSound", "categoria": "Acessorios", "preco": 249.9},
    {"id": 3, "nome": "Monitor UltraWide 29", "categoria": "Perifericos", "preco": 1399.9}
  ],
  "total": 3
}
```

### 9.3 Mensagem chegando no SQS

Envio de pedido pela API:

```powershell
$body = @{ cliente="Aluno PSC"; produto_id=1; quantidade=2 } | ConvertTo-Json
Invoke-RestMethod -Uri "http://ec2-100-56-242-8.compute-1.amazonaws.com/api/v1/pedidos" -Method POST -ContentType "application/json" -Body $body
```

Resposta da API:

```text
Pedido recebido e enviado para processamento.
```

Consulta da fila SQS:

```powershell
aws sqs get-queue-attributes --queue-url "https://sqs.us-east-1.amazonaws.com/661075516368/pedidos-a-processar" --attribute-names ApproximateNumberOfMessages ApproximateNumberOfMessagesNotVisible --output table
```

Resultado observado:

```text
ApproximateNumberOfMessages           0
ApproximateNumberOfMessagesNotVisible 0
```

O valor `0` é esperado após o processamento, pois a Lambda consumiu a mensagem rapidamente.

### 9.4 Log da Lambda no CloudWatch

Consulta dos logs da Lambda:

```powershell
aws logs tail /aws/lambda/ecommerce-psc-avancado-process-order --since 30m
```

Trecho observado no CloudWatch Logs:

```text
Pedido processado: pedido_id=5004a628-9639-4c32-8a73-3886895b8943
cliente=Aluno PSC
produto_id=1
quantidade=2
valor_total=8599.8
```

Essas evidências demonstram o fluxo completo: usuário, EC2, SQS, Lambda e CloudWatch Logs.

### 9.5 Validações complementares

Durante a execução, também foram coletadas evidências de:

- Instalação do Terraform.
- `terraform init` executado com sucesso.
- `terraform validate` retornando configuração válida.
- `terraform plan` gerando plano de criação/substituição.
- Credenciais AWS configuradas via AWS CLI.

## 10. Auditoria da EC2

O vídeo do módulo reforça a importância de validar a automação da instância após o provisionamento. Caso tenha configurado `key_name`, acesse a EC2 por SSH:

```bash
ssh -i SUA_CHAVE.pem ec2-user@DNS_PUBLICO_DA_EC2
```

No Windows PowerShell, caso a chave apresente permissões abertas, ajuste antes do SSH:

```powershell
icacls "SUA_CHAVE.pem" /inheritance:r /grant:r "$($env:USERNAME):(R)"
```

Dentro da EC2, use os comandos abaixo para verificar se o `user_data` executou corretamente e se a API está ativa:

```bash
sudo tail -n 80 /var/log/ecommerce-api-setup.log
sudo tail -n 80 /var/log/cloud-init-output.log
sudo systemctl status ecommerce-api --no-pager
sudo journalctl -u ecommerce-api -n 80 --no-pager
```

Essas saídas também podem ser usadas como evidência complementar da aplicação em execução.

## 11. Encerramento do ambiente

Para evitar custos, destrua os recursos ao final da validação:

```bash
terraform destroy
```

## 12. Critérios da atividade atendidos

| Requisito | Status |
| --- | --- |
| VPC criada via Terraform | Atendido |
| Subnet pública criada via Terraform | Atendido |
| Internet Gateway e Route Table | Atendido |
| Security Group com HTTP e SSH | Atendido |
| EC2 provisionada automaticamente | Atendido |
| APIs de Produtos e Pedidos | Atendido |
| Fila SQS `pedidos-a-processar` | Atendido |
| Lambda com trigger SQS | Atendido |
| Logs automáticos no CloudWatch | Atendido |
| Variáveis para nome, região e CIDR | Atendido |
| Código organizado por responsabilidade | Atendido |
| README com arquitetura, execução, testes e evidências | Atendido |

## 13. Considerações finais

A solução demonstra a aplicação de conceitos essenciais de Cloud Computing, como automação de infraestrutura, segregação de responsabilidades, comunicação assíncrona, serverless computing e observabilidade. O uso do Terraform torna o ambiente reproduzível, auditável e adequado para evolução futura, aproximando a atividade de práticas utilizadas em ambientes profissionais.
