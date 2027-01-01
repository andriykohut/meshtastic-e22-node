# Troubleshooting

## Won't flash

No USB drive after shorting `RST` to `GND` twice: do it faster, within about half a second, and
try another cable. Charge-only USB-C cables are common.

If Meshtastic is already running, `meshtastic --enter-dfu` gets there without touching the board.

Flashed but never starts: check `INFO_UF2.TXT` for the SoftDevice version. The stock build needs
S140 6.1.x.

Crashes or odd behaviour after switching firmware: flash
`Meshtastic_nRF52_factory_erase_v3_S140_6.1.0.uf2` from the same release zip, then the firmware
again. This wipes all settings.

## Radio

| Symptom | Cause |
|---|---|
| No `SX1268 init success` in the log | BUSY, NRST, DIO1 or an SPI line miswired; SPI run too long; no 3.3 V at the E22 |
| Receives, but nobody hears it | Pins 7 and 8 (TXEN and DIO2) not bridged; RP-SMA/SMA mismatch |
| Transmits, but never receives | RXEN not wired to P0.17 |
| Neither, and init succeeded | Region unset, or different from the other node's |
| Reboots when transmitting | Capacitors missing or too far from the E22; cell nearly empty |
| BUSY stuck high, locks up after working | Known with this module under RadioLib. Shorter SPI wires, more capacitance. See meshtastic/firmware#6692 |

## GPS

No fix ever: TX/RX swapped, no view of the sky, or the breakout's AMS1117 regulator dropping the
rail below 2.7 V. Check which LDO is fitted.

## Power

Cell doesn't charge: try a USB-A to USB-C cable, then check the cell's polarity at B+ and B−.

No power from a charged cell: plug in the TP4056's USB for a moment. Its protection can stay off
after the cell is first connected or has run flat.

Battery percentage wrong: see [battery sense](build.md#battery-sense). Stuck or nonsense values
usually mean a bad joint on the divider.

Long press shuts down but doesn't disconnect the cell. Press the button to wake it. The rocker
switch is the real off.

## Other

Blank screen — SDA/SCL swapped, missing pull-ups, or a display that isn't an SSD1306.
