;==============================================================
; AUTOMATIC STAMPING MACHINE - 8051 (AT89S52) ASSEMBLY
;--------------------------------------------------------------
; Stepper motor (via ULN2003 driver) moves the stamp DOWN a fixed
; number of steps, holds, then moves it back UP. No position
; sensors are used - accuracy comes from counting step pulses,
; so every cycle is repeatable.
;
; Hardware connections
;   P1.0 - P1.3  -> ULN2003 IN1 - IN4 (stepper coil A, B, C, D)
;   P3.0         -> START push button (active LOW, to GND)
;   P3.1         -> STOP  push button (active LOW, to GND)
;   P2.0         -> Indicator LED (ON while machine is running)
;   Crystal      -> 11.0592 MHz
;
; Stepping mode: 2-phase full step (good torque)
; Sequence (forward): 09H, 0CH, 06H, 03H
;==============================================================

STEPS_DOWN  EQU 100          ; steps for stamp to go down
STEPS_UP    EQU 100          ; same steps to return (must match)

START_BTN   BIT P3.0
STOP_BTN    BIT P3.1
LED         BIT P2.0

            ORG 0000H
            SJMP INIT

;--------------------------------------------------------------
INIT:       MOV  SP, #60H    ; move stack out of register banks
            MOV  P1, #00H    ; coils off
            CLR  LED
            SETB START_BTN   ; make pins inputs
            SETB STOP_BTN
            MOV  R0, #00H    ; R0 = current step index (0-3)

;--------------------------------------------------------------
; Wait for START button
;--------------------------------------------------------------
WAIT_START: JB   START_BTN, WAIT_START   ; loop while not pressed
            ACALL DEBOUNCE
            JB   START_BTN, WAIT_START   ; false trigger check
            SETB LED

;--------------------------------------------------------------
; Main stamping cycle (repeats until STOP is pressed)
;--------------------------------------------------------------
CYCLE:      ; ---- 1. Move stamp DOWN ----
            MOV  R2, #STEPS_DOWN
DOWN_LOOP:  ACALL STEP_FWD
            ACALL STEP_DELAY
            DJNZ R2, DOWN_LOOP

            ; ---- 2. Hold so the ink transfers ----
            MOV  R4, #100            ; 100 x 5 ms = about 0.5 s
HOLD_LOOP:  ACALL STEP_DELAY
            DJNZ R4, HOLD_LOOP

            ; ---- 3. Move stamp UP ----
            MOV  R2, #STEPS_UP
UP_LOOP:    ACALL STEP_REV
            ACALL STEP_DELAY
            DJNZ R2, UP_LOOP

            ; ---- 4. Rest before next stamp (object feed time) ----
            MOV  P1, #00H            ; release coils
            MOV  R4, #200            ; about 1 s
REST_LOOP:  ACALL STEP_DELAY
            DJNZ R4, REST_LOOP

            ; ---- 5. Check STOP button ----
            JB   STOP_BTN, CYCLE     ; not pressed -> next cycle
            ACALL DEBOUNCE
            MOV  P1, #00H
            CLR  LED
            SJMP WAIT_START

;--------------------------------------------------------------
; STEP_FWD : advance one step in forward direction
;--------------------------------------------------------------
STEP_FWD:   INC  R0
            CJNE R0, #04H, SF_OUT
            MOV  R0, #00H
SF_OUT:     MOV  A, R0
            MOV  DPTR, #STEP_TABLE
            MOVC A, @A+DPTR
            MOV  P1, A
            RET

;--------------------------------------------------------------
; STEP_REV : go back one step (reverse direction)
;--------------------------------------------------------------
STEP_REV:   DEC  R0
            CJNE R0, #0FFH, SR_OUT
            MOV  R0, #03H
SR_OUT:     MOV  A, R0
            MOV  DPTR, #STEP_TABLE
            MOVC A, @A+DPTR
            MOV  P1, A
            RET

;--------------------------------------------------------------
; STEP_DELAY : about 5 ms (sets motor speed)
; Increase the value of R6 to slow the motor down.
;--------------------------------------------------------------
STEP_DELAY: MOV  R6, #09H
SD_OUTER:   MOV  R7, #0FAH
SD_INNER:   DJNZ R7, SD_INNER
            DJNZ R6, SD_OUTER
            RET

;--------------------------------------------------------------
; DEBOUNCE : about 20 ms delay for push buttons
;--------------------------------------------------------------
DEBOUNCE:   MOV  R5, #04H
DB_LOOP:    ACALL STEP_DELAY
            DJNZ R5, DB_LOOP
            RET

;--------------------------------------------------------------
; Step pattern lookup table
;--------------------------------------------------------------
STEP_TABLE: DB 09H, 0CH, 06H, 03H

            END
