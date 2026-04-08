#!/usr/bin/env python3
"""Quick test: ping device, then trigger a bounce."""

import sys
import glob
import serial
import time


def find_port():
    candidates = glob.glob("/dev/cu.usbmodem*") + glob.glob("/dev/ttyACM*")
    if not candidates:
        print("ERROR: No device found. Is the XIAO plugged in?")
        sys.exit(1)
    return candidates[0]


def send(s, cmd):
    s.write((cmd + "\n").encode())
    return s.readline().decode().strip()


port = find_port()
print(f"Found device: {port}")

with serial.Serial(port, 115200, timeout=2) as s:
    time.sleep(0.1)

    resp = send(s, "PING")
    print(f"PING -> {resp}")
    assert resp == "PONG", "Device did not respond to PING"

    print("Triggering BOUNCE...")
    resp = send(s, "BOUNCE")
    print(f"BOUNCE -> {resp}")
    assert resp == "OK"

    print("All good! Clawd is alive.")
