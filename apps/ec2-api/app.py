import json
import os
import uuid
from datetime import datetime, timezone

import boto3
from botocore.exceptions import BotoCoreError, ClientError
from flask import Flask, jsonify, request


app = Flask(__name__)

AWS_REGION = os.getenv("AWS_REGION", "us-east-1")
SQS_QUEUE_URL = os.getenv("SQS_QUEUE_URL")

sqs = boto3.client("sqs", region_name=AWS_REGION)

PRODUCTS = [
    {
        "id": 1,
        "nome": "Notebook CloudBook Pro",
        "categoria": "Informatica",
        "preco": 4299.90,
    },
    {
        "id": 2,
        "nome": "Headset DevSound",
        "categoria": "Acessorios",
        "preco": 249.90,
    },
    {
        "id": 3,
        "nome": "Monitor UltraWide 29",
        "categoria": "Perifericos",
        "preco": 1399.90,
    },
]


@app.get("/")
def index():
    return jsonify(
        {
            "service": "ecommerce-api",
            "description": "APIs de Produtos e Pedidos para o projeto PSC avancado.",
            "endpoints": {
                "health": "GET /health",
                "produtos": "GET /produtos",
                "pedidos": "POST /pedidos",
            },
        }
    )


@app.get("/health")
@app.get("/api/v1/health")
def health():
    return jsonify({"service": "ecommerce-api", "status": "ok"})


@app.get("/produtos")
@app.get("/api/v1/produtos")
def list_products():
    return jsonify({"produtos": PRODUCTS, "total": len(PRODUCTS)})


@app.post("/pedidos")
@app.post("/api/v1/pedidos")
def create_order():
    payload = request.get_json(silent=True) or {}
    cliente = payload.get("cliente")
    produto_id = payload.get("produto_id")
    quantidade = payload.get("quantidade", 1)

    validation_errors = []
    if not cliente:
        validation_errors.append("Campo 'cliente' e obrigatorio.")
    if type(produto_id) is not int:
        validation_errors.append("Campo 'produto_id' deve ser um numero inteiro.")
    if type(quantidade) is not int or quantidade <= 0:
        validation_errors.append("Campo 'quantidade' deve ser um inteiro positivo.")

    product = next((item for item in PRODUCTS if item["id"] == produto_id), None)
    if type(produto_id) is int and not product:
        validation_errors.append("Produto informado nao encontrado.")

    if validation_errors:
        return jsonify({"errors": validation_errors}), 400

    if not SQS_QUEUE_URL:
        return (
            jsonify(
                {
                    "error": "SQS_QUEUE_URL nao configurada.",
                    "message": "Verifique o user_data e as variaveis do Terraform.",
                }
            ),
            500,
        )

    order = {
        "pedido_id": str(uuid.uuid4()),
        "cliente": cliente,
        "produto_id": produto_id,
        "produto_nome": product["nome"],
        "quantidade": quantidade,
        "valor_unitario": product["preco"],
        "valor_total": round(product["preco"] * quantidade, 2),
        "status": "recebido",
        "created_at": datetime.now(timezone.utc).isoformat(),
    }

    try:
        sqs.send_message(
            QueueUrl=SQS_QUEUE_URL,
            MessageBody=json.dumps(order, ensure_ascii=False),
        )
    except (BotoCoreError, ClientError) as exc:
        return (
            jsonify(
                {
                    "error": "Falha ao enviar pedido para o SQS.",
                    "details": str(exc),
                }
            ),
            502,
        )

    return (
        jsonify(
            {
                "message": "Pedido recebido e enviado para processamento.",
                "pedido": order,
            }
        ),
        201,
    )


if __name__ == "__main__":
    app.run(host="0.0.0.0", port=8080)
