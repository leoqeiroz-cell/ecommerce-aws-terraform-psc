import json
import logging


logger = logging.getLogger()
logger.setLevel(logging.INFO)


def handler(event, context):
    processed = 0

    for record in event.get("Records", []):
        body = record.get("body", "{}")

        try:
            order = json.loads(body)
        except json.JSONDecodeError:
            logger.warning("Mensagem recebida com JSON invalido: %s", body)
            continue

        logger.info(
            "Pedido processado: pedido_id=%s cliente=%s produto_id=%s quantidade=%s valor_total=%s",
            order.get("pedido_id"),
            order.get("cliente"),
            order.get("produto_id"),
            order.get("quantidade"),
            order.get("valor_total"),
        )
        processed += 1

    return {
        "statusCode": 200,
        "body": json.dumps(
            {
                "message": "Processamento concluido.",
                "pedidos_processados": processed,
            }
        ),
    }
