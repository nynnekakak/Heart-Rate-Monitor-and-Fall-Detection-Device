"""
model.py – Health condition classification logic.

Rules:
  - temperature > 38 °C   → FEVER
  - bpm > 120              → HIGH_HEART_RATE
  - otherwise              → NORMAL
"""

from __future__ import annotations

# ─── Thresholds ───────────────────────────────────────────────────────────────
TEMP_FEVER_THRESHOLD   = 38.0   # °C
BPM_HIGH_THRESHOLD     = 120.0  # beats per minute

# ─── Result labels ────────────────────────────────────────────────────────────
STATUS_FEVER            = "FEVER"
STATUS_HIGH_HEART_RATE  = "HIGH_HEART_RATE"
STATUS_NORMAL           = "NORMAL"


def classify(bpm: float, temp: float) -> str:
    """
    Classify health status based on BPM and body temperature.

    Parameters
    ----------
    bpm  : beats per minute
    temp : body temperature in Celsius

    Returns
    -------
    One of STATUS_FEVER, STATUS_HIGH_HEART_RATE, or STATUS_NORMAL.
    """
    if temp > TEMP_FEVER_THRESHOLD:
        return STATUS_FEVER
    if bpm > BPM_HIGH_THRESHOLD:
        return STATUS_HIGH_HEART_RATE
    return STATUS_NORMAL
