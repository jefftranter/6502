Test ROM for Signature Analysis
===============================

This code is a special ROM used to demonstrate using an HP 5005B Signature Multimeter. The ROM code exercises varies signals and the 5005B can measure signatures to verify correct operation.

It should work with other signature analyzers, provided that they use the same HP CRC algorithm.

Connect the HP 5005B as follows:

```
CLOCK = PHI2 (falling edge)
START = VIA PB0 (rising edge)
STOP  = VIA PB1 (rising edge)
DATA  = Test point
```

Connect VIA PA0 and PA1 lines to GND or VCC to select the diagnostic operating mode:

```
00 = Address bus
01 = Data bus
10 = Memory decoding
11 = NOP generator
```

The following signatures are for a known good board running at 2 MHz.

```
Signal Signature
------ ---------
PHI2   Frequency: 2000 kHz
SCLK   Frequency: 1843 kHz
R/W    5U70
A0     7PCF
A1     6122
A2     HF32
A3     PU10
A4     8378
A5     F019
A6     7713
A7     CC98
A8     8310
A9     0615
A10    24H8
A11    766C
A12    U10C
A13    AU1H
A14    4A0P
A15    U6U2
D0     HPU4
D1     6H7C
D2     5UA2
D3     F010
D4     P367
D5     CFU5
D6     5A72
D7     4H39
```
