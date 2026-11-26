; ============================================================
; 6502 Signature Analysis ROM
;
; Target:
;   6502 CPU, 2 MHz
;   RAM:       $0000-$7FFF
;   6522 VIA:  $8000-$800F
;   6850 ACIA: $A000-$A001
;   ROM:       $C000-$FFFF (16 KB)
;
; Assembler: CC65 ca65
;
; HP 5005B connections:
;   CLOCK = PHI2 (falling edge)
;   START = VIA PB0 (rising edge)
;   STOP  = VIA PB1 (rising edge)
;   DATA  = Test point
;
; VIA Port A:
;   PA1:PA0 select diagnostic mode
;
; Modes:
;   00 = Address bus
;   01 = Data bus
;   10 = Memory decoding
;   11 = NOP generator
;
; START and STOP are brief active-high pulses.
;
; ============================================================

        .setcpu "6502"

; ------------------------------------------------------------
; VIA register definitions
; ------------------------------------------------------------

VIA_ORB       = $8000
VIA_ORA       = $8001
VIA_DDRB      = $8002
VIA_DDRA      = $8003

VIA_ACR       = $800B
VIA_PCR       = $800C
VIA_IFR       = $800D
VIA_IER       = $800E
VIA_ORA_NH    = $800F

; ------------------------------------------------------------
; 6850 ACIA register definitions
; ------------------------------------------------------------

ACIA_STATUS   = $A000
ACIA_RXDATA   = $A001

; ------------------------------------------------------------
; RAM test location
; ------------------------------------------------------------

RAM_TEST      = $7F00

; ------------------------------------------------------------
; Code
; ------------------------------------------------------------

        .segment "CODE"

RESET:

        SEI
        CLD

        LDX #$FF
        TXS

; ------------------------------------------------------------
; Initialize VIA
; ------------------------------------------------------------

        LDA #$00
        STA VIA_ORB

        ; Port A is entirely input
        STA VIA_DDRA

        ; Port B bits 0 and 1 are outputs
        LDA #$03
        STA VIA_DDRB

        ; Disable shift register and timers
        LDA #$00
        STA VIA_ACR

        ; Configure control pins as inputs
        STA VIA_PCR

        ; Clear pending interrupts
        LDA #$7F
        STA VIA_IFR

        ; Disable all VIA interrupts
        STA VIA_IER

; ------------------------------------------------------------
; Main diagnostic loop
; ------------------------------------------------------------

MAIN:

        ; Read diagnostic mode from PA1:PA0

        LDA VIA_ORA_NH
        AND #$03

        CMP #$00
        BNE CHECK_DATA

        JMP MODE_ADDRESS

CHECK_DATA:

        CMP #$01
        BNE CHECK_DECODE

        JMP MODE_DATA

CHECK_DECODE:

        CMP #$02
        BNE CHECK_NOP

        JMP MODE_DECODE

CHECK_NOP:

        JMP MODE_NOP

; ------------------------------------------------------------
; START pulse
;
; PB0 goes HIGH briefly, then LOW.
; Consecutive STA instructions produce approximately
; 2 microseconds of HIGH time at 2 MHz.
; ------------------------------------------------------------

START_PULSE:

        LDA #$01
        STA VIA_ORB

        LDA #$00
        STA VIA_ORB

        RTS

; ------------------------------------------------------------
; STOP pulse
;
; PB1 goes HIGH briefly, then LOW.
; ------------------------------------------------------------

STOP_PULSE:

        LDA #$02
        STA VIA_ORB

        LDA #$00
        STA VIA_ORB

        RTS

; ------------------------------------------------------------
; Mode 0: Address bus
; ------------------------------------------------------------

MODE_ADDRESS:

        JSR START_PULSE

        JSR TEST_ADDRESS

        JMP END_WINDOW

TEST_ADDRESS:

        ; Exercise RAM address lines

        LDA $0000
        LDA $0001
        LDA $0002
        LDA $0004
        LDA $0008
        LDA $0010
        LDA $0020
        LDA $0040
        LDA $0080

        LDA $0100
        LDA $0200
        LDA $0400
        LDA $0800
        LDA $1000
        LDA $2000
        LDA $4000
        LDA $7FFF

        ; Exercise VIA

        LDA $8000
        LDA $8001
        LDA $800F

        ; Exercise ACIA

        LDA $A000
        LDA $A001

        ; Exercise ROM address lines

        LDA $C000
        LDA $D000
        LDA $E000
        LDA $F000
        LDA $F800
        LDA $FC00
        LDA $FE00
        LDA $FF00
        LDA $FF80
        LDA $FFC0
        LDA $FFE0
        LDA $FFF0
        LDA $FFF8
        LDA $FFFC
        LDA $FFFF

        RTS

; ------------------------------------------------------------
; Mode 1: Data bus
; ------------------------------------------------------------

MODE_DATA:

        JSR START_PULSE

        JSR TEST_DATA

        JMP END_WINDOW

TEST_DATA:

        LDX #$00

DATA_LOOP:

        LDA DATA_PATTERNS,X
        STA RAM_TEST

        LDA RAM_TEST

        INX
        CPX #$10
        BNE DATA_LOOP

        RTS

; ------------------------------------------------------------
; Mode 2: Memory decoding
; ------------------------------------------------------------

MODE_DECODE:

        JSR START_PULSE

        JSR TEST_DECODE

        JMP END_WINDOW

TEST_DECODE:

        ; --------------------------------
        ; RAM
        ; --------------------------------

        LDA #$A5
        STA RAM_TEST
        LDA RAM_TEST

        LDA #$5A
        STA RAM_TEST
        LDA RAM_TEST

        ; --------------------------------
        ; VIA
        ; --------------------------------

        LDA VIA_ORB
        LDA VIA_ORA_NH
        LDA VIA_DDRB
        LDA VIA_DDRA
        LDA VIA_ACR
        LDA VIA_PCR
        LDA VIA_IFR
        LDA VIA_IER

        ; --------------------------------
        ; ACIA
        ; --------------------------------

        ; Read status register

        LDA ACIA_STATUS

        ; Read receive data register.
        ; This may consume a pending character.

        LDA ACIA_RXDATA

        ; --------------------------------
        ; ROM
        ; --------------------------------

        LDA $C000
        LDA $D000
        LDA $E000
        LDA $F000
        LDA $FFFF

        RTS

; ------------------------------------------------------------
; Mode 3: NOP generator
; ------------------------------------------------------------

MODE_NOP:

        JSR START_PULSE

        JSR TEST_NOP

        JMP END_WINDOW

TEST_NOP:

        .repeat 32
            NOP
        .endrepeat

        RTS

; ------------------------------------------------------------
; End measurement window
; ------------------------------------------------------------

END_WINDOW:

        JSR STOP_PULSE

        JMP MAIN

; ------------------------------------------------------------
; Data bus test patterns
; Walking ones followed by walking zeros
; ------------------------------------------------------------

DATA_PATTERNS:

        .byte $01,$02,$04,$08
        .byte $10,$20,$40,$80

        .byte $FE,$FD,$FB,$F7
        .byte $EF,$DF,$BF,$7F

; ------------------------------------------------------------
; Interrupt vectors
; ------------------------------------------------------------

        .segment "VECTORS"

        .word RESET             ; NMI
        .word RESET             ; RESET
        .word RESET             ; IRQ/BRK
