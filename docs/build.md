# Build notes

## Power

```
18650 → TP4056 → rocker switch → Pro Micro B+ → onboard regulator → 3V3 → E22, GPS, OLED
```

The TP4056 board charges the cell and cuts it off before it over-discharges. The Pro Micro's
regulator makes 3.3 V for everything else.

| TP4056 | Connects to |
|---|---|
| B+ / B− | the cell, and nothing else |
| OUT+ | the switch |
| OUT− | Pro Micro GND |

**Don't join B− to OUT−.** The cutoff works by disconnecting one from the other.

Never connect 5 V to the Pro Micro's `B+`. It's a battery input.

The 3.3 V regulator can't boost, so the rail sags with the cell once it drops below roughly
3.5 V. The E22 works down to 1.8 V and the NEO-8M to 2.7 V.

### Charging

Charge through the TP4056's USB port, with the switch on or off. At the stock 1 A a 3400 mAh cell
takes a bit over four hours.

The board gives off over 1 W early in the charge. Mount it clear of the cell and the printed
walls, with some airflow. Charge indoors: cells shouldn't be charged below 0 °C and most TP4056
boards don't check.

If a USB-C board doesn't charge from a USB-C charger, use a USB-A to USB-C cable. Some leave out
the resistors that USB-C chargers look for.

### Two USB ports

The TP4056's port is for charging and goes on the outside of the box. The Pro Micro's is for
flashing and logs, and can stay inside.

Plug in one at a time. Connecting both to the same computer or charger joins B− to OUT− through
the cable grounds.

The Pro Micro has its own charger, nominally 100 mA. It tops up the cell when its USB is connected
and the switch is on. That's harmless, and its charge-current jumper can stay open.

### Decoupling

100 µF and 100 nF from VCC to GND at the E22. Solder the 100 nF directly across the module's VCC
and GND pads (9 and 10): long legs add inductance and defeat the point. The 100 µF should be
within a centimetre or so.

### Battery sense

1 MΩ from `B+` to P0.31, 1.5 MΩ from P0.31 to GND. Don't add a capacitor on P0.31: Meshtastic's
schematic has none, and a capacitor can shift the reading away from the firmware's scale factor.

If the reported voltage is off, compare it with a multimeter and correct it:

```bash
meshtastic --set power.adc_multiplier_override 1.73   # stock value, scale it to match
```

## Radio

Bridge pins 7 (TXEN) and 8 (DIO2) on the E22 with solder or a scrap of wire. They're adjacent.
Check with a multimeter that they're joined to each other and to nothing else.

Pin numbers in the diagram are from Ebyte's manual v1.20. Compare them with the manual for your
revision before soldering.

## GPS

P0.20 is the MCU's transmit pin and goes to the GPS's RX. P0.22 goes to its TX.

P0.24 is the firmware's GPS enable output. Leave it unconnected: the firmware puts a u-blox
receiver to sleep with a serial command, so no power switch is needed.

## Construction

Isolated-pad perfboard, double-sided, plated through-holes. Not stripboard.

To get the header spacing right, mate the female headers onto the Pro Micro's pins first, then
lower the whole thing onto the board and solder from underneath while still mated.

Solder the E22's 1.27 mm pads first, while the board is still bare and you can get an iron in
from any angle. Keep its antenna end at the board edge, away from the cell.

## Antenna

Never key the transmitter without a 50 Ω load on ANT. It can damage the radio, and it can happen
on the first beacon after boot.

Watch connector gender. RP-SMA male threads happily into an SMA female bulkhead and makes no
centre contact at all, which looks exactly like a working assembly. Look inside: SMA female has a
socket, SMA male has a pin. If the bulkhead has a pin and the antenna has a socket, it's RP-SMA.

## Flashing

1. Plug in USB and short `RST` to `GND` twice, quickly. A USB drive appears.
2. Open `INFO_UF2.TXT` on it. It should say `SoftDevice: S140 6.1.x`. The stock build is linked
   for that version and won't start on 7.x.
3. Copy `firmware-nrf52_promicro_diy_tcxo-<version>.uf2` onto the drive. The board reboots and
   the drive disappears.
4. Unplug it and plug it back in.

## Bring-up

Stage it, or you'll be debugging four things at once. `make monitor` shows the log.

1. Bare board over USB — flash, then connect from the phone app. Leave the region unset, so it
   can't transmit.
2. Cell, TP4056 and switch — unplug USB and check polarity with a multimeter first. Check 3.3 V
   on `3V3`. A new TP4056 board may give no output until its USB is plugged in once.
3. OLED — Meshtastic splash should appear.
4. GPS — watch for a fix. The first one outdoors can take 15 minutes.
5. LoRa, **antenna attached** — look for `SX1268 init success` in the log, then set the region.

Warnings like `No RF95 radio` and `No SX1262 radio` before that line are normal. The firmware
tries each supported chip in turn.

## Region

EU_433 and UA_433 both cap transmit power at 10 dBm with a 10% duty cycle, well below the
module's 22 dBm. The firmware handles the clamping.

They aren't interchangeable. LONG_FAST lands on 433.875 MHz in EU_433 and 434.375 MHz in UA_433,
so nodes on different settings don't hear each other. Use whatever the local mesh uses.

Worth knowing that 433 is heavily congested — RC gear, telemetry, and assorted noise. Expect a
worse noise floor than the link budget suggests.
