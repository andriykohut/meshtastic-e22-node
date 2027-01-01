# BOM

Excludes the modules I already had (E22-400M22S, GY-NEO8MV2, SSD1306, TP4056) and the antenna
and pigtail.

| Qty | Part | Notes |
|---|---|---|
| 1 | nRF52840 Pro Micro | Also sold as SuperMini nRF52840 or nice!nano compatible. The listing must say **nRF52840**: the older ATmega32U4 Pro Micro looks the same and can't run Meshtastic. |
| 1 | 18650, 3400–3500 mAh | Bare or protected, the TP4056 board has the cutoff. Anything claiming 5000 mAh+ is fake. |
| 1 | 18650 holder, PCB mount | Keystone 1043 style, about 77 mm long. Protected cells are a few mm longer than bare ones and may not fit. |
| 1 | KCD1-101 rocker switch | Two pins means ON-OFF. Three means changeover, which won't disconnect anything. |
| 1 | 100 µF electrolytic, low-ESR, 105 °C | 6.3 V or higher. |
| 1 | 100 nF ceramic, 50 V, X7R, 0805 | 16–100 V, any package. Not Y5V. |
| 1 | 1 MΩ, 1% | Top of the battery divider. |
| 1 | 1.5 MΩ, 1% | Bottom of the battery divider. 220k/330k and 680k/1M are the other pairs in Meshtastic's schematic. |
| 1 | Perfboard, double-sided, plated holes, 70×90 mm | Isolated pads, not stripboard. |
| 1 | 2.54 mm female header strip, 40 pin | Cut into two 13-pin lengths to socket the Pro Micro. |
| 1 | 30 AWG silicone wire, assorted | Signals. 22 AWG for the battery. |
| 1 | 12 mm momentary pushbutton, NO | Momentary, not latching — «без фіксації». |
| 1 | M3 brass heat-set inserts | For the printed enclosure. |

Tools that aren't optional: a multimeter, a temperature-controlled iron with a fine tip, and
no-clean flux for the E22's 1.27 mm pads.

## Check before ordering

**Who you'll talk to.** The E22-400M22S can't do 868 MHz. Make sure there is a 433 MHz mesh
nearby, and find out which region setting it uses (see [build.md](build.md#region)).

**Whether you need the GPS.** A node that never moves can have a fixed position set in the app.
Leaving the GPS out changes nothing else.

**The TP4056 board.** It needs `OUT+` and `OUT−` pads as well as `B+` and `B−`. Boards with only
the B pads have no over-discharge cutoff.

**The GPS breakout's regulator.** If it's an **AMS1117-3.3** its 1.1 V dropout means 3.3 V in
gives ~2.2 V out, below the NEO-8M's 2.7 V minimum, and it will never get a fix. MIC5205 or
HT7333 are fine. If it is an AMS1117, bridge its input to output — it has no job on a 3.3 V rail.

Also worth having: a second, commercial 433 MHz node. One node on its own shows you an empty
node list and nothing else, so you can't tell a broken radio from an empty mesh. Check the band
variant really covers 433 — plenty of "433/470 MHz" boards are matched for 470–510.
