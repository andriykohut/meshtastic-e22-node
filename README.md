# 433 MHz Meshtastic node

A Meshtastic node built around an nRF52840 Pro Micro and an Ebyte E22-400M22S, running on a
single 18650. I wrote this up so I can rebuild it in a year when I've forgotten how it goes
together.

Not a product, not a kit. A microcontroller board, a LoRa module and a GPS on perfboard in a
printed box.

## Hardware

| | |
|---|---|
| MCU | nRF52840 Pro Micro (SuperMini / nice!nano compatible) |
| Radio | Ebyte E22-400M22S — SX1268, 410–493 MHz |
| GPS | GY-NEO8MV2 (u-blox NEO-8M) |
| Display | SSD1306 128×64, I²C |
| Power | 1× 18650, TP4056 charger at 1 A, 3.3 V from the Pro Micro's regulator |
| Firmware | Stock Meshtastic, `nrf52_promicro_diy_tcxo` |
| Region | EU_433 |

## Layout

```
hardware/     harness.yml, the source for all wiring
docs/         wiring diagram, build notes, BOM, troubleshooting
```

## Wiring

![harness](docs/harness.png)

Generated from `hardware/harness.yml` with [WireViz](https://github.com/wireviz/WireViz) — edit
the YAML, run `make harness` (uses [uv](https://github.com/astral-sh/uv), and needs Graphviz).

The MCU pins are the ones the stock firmware expects, so they aren't free to move. Most boards
print them without the dot: P1.13 is `113`, P0.02 is `002`.

## Firmware

Nothing to compile. Download `firmware-nrf52840-<version>.zip` from the
[Meshtastic releases](https://github.com/meshtastic/firmware/releases) and take
`firmware-nrf52_promicro_diy_tcxo-<version>.uf2` out of it. Flashing steps are in
[docs/build.md](docs/build.md#flashing).

Then set the region, or it won't transmit at all. Use the phone app, or:

```bash
make configure                   # EU_433, LONG_FAST
make configure REGION=UA_433
```

`make configure` and `make monitor` need the
[Meshtastic CLI](https://meshtastic.org/docs/software/python/cli/).

## Things that are easy to get wrong

**TXEN has to be bridged to DIO2.** They are separate pads on the E22 (7 and 8) and nothing
joins them inside the module. The firmware switches the transmit path through DIO2, so without
the bridge the radio starts, receives, and transmits next to nothing. RXEN goes to P0.17.

**The E22 runs from 3V3, never from B+.** Its absolute maximum is 3.7 V and a charged cell is
4.2 V.

**The TP4056's B− and OUT− must stay separate.** B− goes to the cell only and OUT− is the node's
ground. Joining them bypasses the over-discharge cutoff, and the Pro Micro doesn't have one.
Plugging both USB ports into the same computer or charger joins them too.

**The E22-400M22S is an SX1268, not an SX1262.** The stock firmware tries both, so this only
matters when reading the log.

## Status

Not built yet. The wiring has been checked against Meshtastic's schematic and pin definitions
and against Ebyte's manual, but not on hardware.

Expected runtime is around four days per charge, assuming a 30 mA average. That is an estimate
to replace with a measurement.

Ideas, in no particular order:

- [ ] Proper PCB instead of perfboard
- [ ] SHT41 on the I²C bus for temperature telemetry
- [ ] Better antenna — the monopole has no counterpoise worth the name

## Licence

MIT, see [LICENSE](LICENSE). The Meshtastic firmware itself is GPL-3.0.
