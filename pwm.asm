;=========================================================
; 8051 PWM Generator with Frequency & Duty Control
;---------------------------------------------------------
; MCU: 8051 / AT89C51
; XTAL: 48 MHz
; Function:
;   - Generate PWM at 5 kHz or 10 kHz using Timer0
;   - Duty cycle adjustable 0–100% (step 10%)
;   - Frequency & duty controlled by push buttons
;---------------------------------------------------------
; Author: [Your Name]
; Year  : 2025
;=========================================================

;---------------------------------------------------------
; BIT & VARIABLE DECLARATIONS
;---------------------------------------------------------
CHON     BIT 20H.0   ; Select PWM frequency (0 = 5kHz, 1 = 10kHz)
NN       BIT 20H.1   ; Key pressed flag (debounce)
N10K     BIT P3.0    ; Button: select 10kHz
N5K      BIT P3.1    ; Button: select 5kHz
NT       BIT P3.2    ; Button: increase duty cycle
NG       BIT P3.3    ; Button: decrease duty cycle

DUTY     EQU A       ; Temporary duty counter
DUTY_DAT EQU R7      ; Target duty (0–20)

;---------------------------------------------------------
; VECTOR TABLE
;---------------------------------------------------------
            ORG 0000H
            LJMP MAIN              ; Reset vector

            ORG 000BH
            LJMP TIMER0_ISR        ; Timer0 interrupt vector

;---------------------------------------------------------
; MAIN PROGRAM
;---------------------------------------------------------
MAIN:       
            ; Timer0 setup: 8-bit auto reload
            MOV TMOD, #02H         
            MOV TH0,  #(-40)       ; 10 µs period (for 5 kHz)
            MOV TL0,  #(-40)

            MOV IE,   #82H         ; Enable Timer0 interrupt
            SETB TR0               ; Start Timer0

            MOV DUTY_DAT, #10      ; Initial duty = 50%
            CLR CHON               ; Default: 5 kHz
            CLR P2.0               ; Clear 10kHz output pin

MAIN_LOOP:  
            ACALL SCAN_KEYS        ; Poll buttons
            SJMP  MAIN_LOOP        ; Repeat forever

;---------------------------------------------------------
; SUBROUTINE: SCAN_KEYS
; Scan and process push button inputs
;---------------------------------------------------------
SCAN_KEYS:  
            JNB NN, KEY_CHECK      ; If NN=0, already pressed before

; --- Check N10K ---
KEY_N10K:   JB  N10K, KEY_N5K      ; Skip if not pressed
            CLR NN                 ; Mark as pressed
            SETB CHON              ; Select 10 kHz
            CLR P2.1               ; Disable 5kHz pin
            MOV TH0, #(-20)        ; Reload for 5 µs (10 kHz)
            MOV TL0, #(-20)

; --- Check N5K ---
KEY_N5K:    JB  N5K, KEY_NT        ; Skip if not pressed
            CLR NN
            CLR CHON               ; Select 5 kHz
            CLR P2.0               ; Disable 10kHz pin
            MOV TH0, #(-40)        ; Reload for 10 µs (5 kHz)
            MOV TL0, #(-40)

; --- Check NT (Increase Duty) ---
KEY_NT:     JB  NT, KEY_NG
            CLR NN
            INC DUTY_DAT
            INC DUTY_DAT            ; Increase by 2 (~10%)
            CJNE R7, #21, INC_OK
            MOV DUTY_DAT, #19
            SJMP KEY_NG
INC_OK:     CJNE R7, #22, KEY_NG
            MOV DUTY_DAT, #20

; --- Check NG (Decrease Duty) ---
KEY_NG:     JB  NG, EXIT_KEYS
            CLR NN
            CJNE R7, #00, DEC_OK
            SJMP EXIT_KEYS
DEC_OK:     DEC DUTY_DAT

; --- Release check (debounce) ---
KEY_CHECK:  JNB N10K, EXIT_KEYS
            JNB N5K,  EXIT_KEYS
            JNB NT,   EXIT_KEYS
            JNB NG,   EXIT_KEYS
            SETB NN                 ; All keys released → ready

EXIT_KEYS:  RET

;---------------------------------------------------------
; INTERRUPT SERVICE: TIMER0_ISR
; Generate PWM at selected frequency
;---------------------------------------------------------
TIMER0_ISR: 
            DEC DUTY               ; Duty countdown

            JNB CHON, PWM_5K       ; If CHON=0 → 5 kHz
;-------------------
; 10 kHz PWM (P2.0)
;-------------------
PWM_10K:    CJNE DUTY,#0,CHK10A
            CJNE DUTY,DUTY_DAT,CHK10B
            MOV DUTY,#20
            CLR P2.0
            SJMP EXIT_ISR
CHK10B:     MOV DUTY,#20
            CJNE DUTY,DUTY_DAT,SET10_LOW
            SJMP CHK10A
SET10_LOW:  CLR P2.0
CHK10A:     CJNE DUTY,DUTY_DAT,EXIT_ISR
            SETB P2.0
            SJMP EXIT_ISR

;-------------------
; 5 kHz PWM (P2.1)
;-------------------
PWM_5K:     CJNE DUTY,#0,CHK5A
            CJNE DUTY,DUTY_DAT,CHK5B
            MOV DUTY,#20
            CLR P2.1
            SJMP EXIT_ISR
CHK5B:      MOV DUTY,#20
            CJNE DUTY,DUTY_DAT,SET5_LOW
            SJMP CHK5A
SET5_LOW:   CLR P2.1
CHK5A:      CJNE DUTY,DUTY_DAT,EXIT_ISR
            SETB P2.1

EXIT_ISR:   RETI

;---------------------------------------------------------
; END OF PROGRAM
;---------------------------------------------------------
            END
