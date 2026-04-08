# USB-Clawd Firmware
# Target: Seeed XIAO RP2040 running CircuitPython 9.x
#
# Wiring:
#   Servo signal -> GPIO26 (A0, pin 0 on XIAO)
#   Servo power  -> 5V (VBUS pin)
#   Servo ground -> GND
#
# USB serial commands (newline-terminated):
#   BOUNCE  - run jump animation
#   IDLE    - return to rest position
#   PING    - reply with PONG (health check)

import board
import pwmio
from adafruit_motor import servo
import supervisor
import sys
import time

# --- Servo setup ---
# SG90 pulse width: 500us (0°) to 2400us (180°)
pwm = pwmio.PWMOut(board.A0, duty_cycle=0, frequency=50)
clawd = servo.Servo(pwm, min_pulse=500, max_pulse=2400)

REST_ANGLE = 90     # figure sits level
UP_ANGLE   = 70     # figure jumps up (adjust to taste)
DOWN_ANGLE = 100    # figure drops down

def bounce(count=4, speed=0.07):
    for _ in range(count):
        clawd.angle = UP_ANGLE
        time.sleep(speed)
        clawd.angle = DOWN_ANGLE
        time.sleep(speed)
    clawd.angle = REST_ANGLE

def idle():
    clawd.angle = REST_ANGLE

# Start at rest
idle()

# --- Main loop: read USB serial commands ---
buf = ""

while True:
    if supervisor.runtime.serial_bytes_available:
        chunk = sys.stdin.read(supervisor.runtime.serial_bytes_available)
        buf += chunk
        while "\n" in buf:
            line, buf = buf.split("\n", 1)
            cmd = line.strip().upper()
            if cmd == "BOUNCE":
                bounce()
                sys.stdout.write("OK\n")
            elif cmd == "IDLE":
                idle()
                sys.stdout.write("OK\n")
            elif cmd == "PING":
                sys.stdout.write("PONG\n")
    time.sleep(0.01)
