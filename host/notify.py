#!/usr/bin/env python3
"""
Send BOUNCE command to USB-Clawd device.
Called by Claude Code Stop hook.
"""

import sys
import glob
import serial
import time

BAUD = 115200
TIMEOUT = 2.0


def find_port():
    # CircuitPython CDC serial shows up as /dev/cu.usbmodem* on macOS
    candidates = glob.glob("/dev/cu.usbmodem*") + glob.glob("/dev/ttyACM*")
    if not candidates:
        return None
    # Prefer the first one; if multiple devices, filter by name or add a flag file
    return candidates[0]


def main():
    port = find_port()
    if not port:
        # Device not plugged in — fail silently so hook doesn't spam errors
        sys.exit(0)

    try:
        with serial.Serial(port, BAUD, timeout=TIMEOUT) as s:
            time.sleep(0.1)          # let the port settle
            s.write(b"BOUNCE\n")
            response = s.readline().decode().strip()
            if response != "OK":
                sys.exit(1)
    except Exception:
        # Device busy or disconnected mid-operation — fail silently
        sys.exit(0)


if __name__ == "__main__":
    main()
