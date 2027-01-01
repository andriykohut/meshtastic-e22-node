# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project Overview

Hardware design and build notes for a custom [Meshtastic](https://meshtastic.org/) node: an nRF52840 Pro Micro, an Ebyte E22-400M22S (SX1268) LoRa module, a u-blox NEO-8M GPS and an SSD1306 display, powered by one 18650 with a TP4056 charger.

There is no firmware in this repo. The node runs Meshtastic's stock `nrf52_promicro_diy_tcxo` build, so the wiring has to follow that variant's pin map.

The node has not been built yet. Don't describe anything in the docs as tested or measured until it has been.

## Commands

```bash
make setup       # uv sync, installs WireViz into .venv
make harness     # regenerate docs/harness.{svg,png} from hardware/harness.yml (needs Graphviz)
make configure   # set region and modem preset over USB; override with REGION=UA_433
make monitor     # serial log over USB
```

`configure` and `monitor` need the Meshtastic CLI, which `make setup` does not install.

## Architecture

- `hardware/harness.yml`: the only source for wiring, including power. Edit it and run `make harness`; never edit the files in `docs/harness.*` by hand.
- `docs/`: build notes, BOM and troubleshooting. They explain the wiring but should not repeat the full pin map.

After changing any MCU pin in `harness.yml`, compare it with `variants/nrf52840/diy/nrf52_promicro_diy_tcxo/variant.h` in meshtastic/firmware (the branch without `EASYPROMICRO`). The schematic PDF next to that file shows the same pins.

WireViz 0.4.1 draws `loops` by row instead of by pin number. The E22 lists all 22 pads in order so that the two match. Look at the rendered TXEN–DIO2 bridge after touching that connector.

## Critical Design Decisions

**TXEN must be bridged to DIO2 on the E22.** They are separate pads (7 and 8) with no internal connection. The firmware drives the transmit side of the RF switch through DIO2. RXEN (pad 6) goes to P0.17. Sources: Ebyte's E22-400M22S manual v1.20 and the comments in Meshtastic's variant.h.

**The E22 is powered from 3V3, never B+.** Its absolute maximum is 3.7 V; a full cell is 4.2 V.

**The TP4056 is the charger.** The Pro Micro's own charger is nominally 100 mA, about a day and a half for this cell. The node is charged indoors, so there is no solar input or cold-charge protection.

**TP4056 B− and OUT− are different nets.** B− goes only to the cell; OUT− is system ground. Joining them bypasses the over-discharge cutoff, which the Pro Micro doesn't have.

**The switch sits after the TP4056,** so the cell charges with the node off.

**No GPS power switch.** P0.24 (GPS enable) stays unconnected. The firmware puts u-blox receivers to sleep over serial.

**SX1268, not SX1262.** The 400 MHz module uses the SX1268. The stock build probes for the SX1262 first, so a "No SX1262 radio" warning before "SX1268 init success" is normal.

## Staged Bring-Up Order

1. Bare board + USB: flash and connect from the app, region unset
2. Cell, TP4056 and switch: check polarity and the 3.3 V rail
3. OLED: splash screen (expected I²C address 0x3C)
4. GPS: first cold fix takes ~15 min outdoors
5. LoRa: antenna **must** be attached before setting the region; look for `SX1268 init success`
