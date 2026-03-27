"""
app.py – IoT Health Monitor MQTT backend.

Subscribes to "health/data", classifies the reading via model.py,
then publishes the result to "health/result".

Usage:
    python app.py
"""

from __future__ import annotations

import json
import logging
import time

import paho.mqtt.client as mqtt

from model import classify

# ─── Logging ─────────────────────────────────────────────────────────────────
logging.basicConfig(
    level=logging.INFO,
    format="%(asctime)s [%(levelname)s] %(message)s",
    datefmt="%Y-%m-%d %H:%M:%S",
)
logger = logging.getLogger(__name__)

# ─── MQTT configuration ──────────────────────────────────────────────────────
BROKER          = "broker.hivemq.com"
PORT            = 1883
CLIENT_ID       = "health-monitor-backend"
TOPIC_DATA      = "health/data"
TOPIC_RESULT    = "health/result"
KEEPALIVE       = 60        # seconds
RECONNECT_DELAY = 5         # seconds between reconnect attempts


# ─── Callbacks ───────────────────────────────────────────────────────────────

def on_connect(client: mqtt.Client, userdata, flags, rc: int) -> None:
    """Called when the broker acknowledges the connection."""
    if rc == 0:
        logger.info("Connected to MQTT broker %s:%s", BROKER, PORT)
        client.subscribe(TOPIC_DATA)
        logger.info("Subscribed to topic: %s", TOPIC_DATA)
    else:
        logger.error("Connection refused – return code %d", rc)


def on_disconnect(client: mqtt.Client, userdata, rc: int) -> None:
    """Called when the client disconnects from the broker."""
    if rc != 0:
        logger.warning("Unexpected disconnect (rc=%d). Will attempt reconnect.", rc)


def on_message(client: mqtt.Client, userdata, msg: mqtt.MQTTMessage) -> None:
    """Called when a message is received on a subscribed topic."""
    try:
        payload = json.loads(msg.payload.decode("utf-8"))
        logger.info("Received data: %s", payload)

        bpm  = float(payload["bpm"])
        temp = float(payload["temp"])

        status = classify(bpm=bpm, temp=temp)

        result = json.dumps({
            "status": status,
            "bpm":    bpm,
            "temp":   temp,
        })

        client.publish(TOPIC_RESULT, result)
        logger.info("Published result → %s : %s", TOPIC_RESULT, result)

    except (KeyError, ValueError, json.JSONDecodeError) as exc:
        logger.error("Failed to process message: %s | error: %s", msg.payload, exc)


# ─── Main ────────────────────────────────────────────────────────────────────

def main() -> None:
    client = mqtt.Client(client_id=CLIENT_ID, clean_session=True)
    client.on_connect    = on_connect
    client.on_disconnect = on_disconnect
    client.on_message    = on_message

    logger.info("Connecting to %s:%s …", BROKER, PORT)

    while True:
        try:
            client.connect(BROKER, PORT, keepalive=KEEPALIVE)
            client.loop_forever()
        except OSError as exc:
            logger.error("Connection error: %s. Retrying in %d s …", exc, RECONNECT_DELAY)
            time.sleep(RECONNECT_DELAY)


if __name__ == "__main__":
    main()
