# Bill of Materials

| Part | Purpose | ~Cost |
|------|---------|-------|
| Seeed XIAO RP2040 | Microcontroller, USB-C host interface | $6 |
| SG90 micro servo | Drives the bounce platform | $2 |
| 3D printed enclosure | Houses MCU + servo | — |
| 3D printed figure | Claude/robot character on top | — |
| M2 screws x4 | Enclosure assembly | — |
| JST-PH 3-pin cable (optional) | Cleaner servo connection | $1 |

# Wiring

```
XIAO RP2040          SG90 Servo
-----------          ----------
A0 (GPIO26)  ──────> Signal (orange/yellow)
5V (VBUS)    ──────> Power  (red)
GND          ──────> Ground (brown/black)
```

# Enclosure design notes

- Box: ~40mm x 30mm x 50mm tall
- XIAO sits at the bottom, USB-C port flush with the bottom face
- Servo mounted horizontally inside, horn pointing up through a slot
- Servo horn connects to a small platform (~20mm square)
- Figure (blocky robot, ~25mm tall) glues or press-fits onto platform
- Platform has a central post that rides in a vertical slot so it only moves up/down
- Travel: ~5mm of vertical bounce is plenty

# Servo angle tuning (firmware/code.py)

Adjust these constants after assembly:
- REST_ANGLE = 90   (figure level)
- UP_ANGLE   = 70   (figure raised ~5mm)
- DOWN_ANGLE = 100  (figure dropped ~3mm for rebound feel)
