; ===========================================================================
; ---------------------------------------------------------------------------
; Object 01 - Sonic the Hedgehog
; ---------------------------------------------------------------------------
; Compilation option
SonicCDBalance = 1 ; 0 = S3K balance behavior, 1 = Sonic CD balance behavior
WalkAnimSixFrames = 0 ; 0 = 8-frame stride, 1 = 6-frame stride

; ---------------------------------------------------------------------------
; Sonic's collision sizes
sonic_width:		equ 18/2				; Sonic's width
sonic_height:		equ 38/2				; Sonic's height
sonic_roll_width:	equ 14/2				; Sonic's width (rolling)
sonic_roll_height:	equ 28/2				; Sonic's height (rolling)
sonic_solid_width:	equ 22/2				; Sonic's width (solid object collision)
sonic_react_width:	equ 16/2				; Sonic's width (object collision)
sonic_duck_height:	equ 20/2				; Sonic's height (object collision, ducking)
sonic_quick_size:	equ 20/2				; Sonic's size (quick terrain find)
sonic_maxspeed:		equ	$600				; Sonic's max speed
sonic_acceleration:	equ	$C				    ; Sonic's acceleration
sonic_deceleration:	equ	$80				    ; Sonic's deceleration
sonic_jumpspeed:	equ	$680			    ; Sonic's jump speed

; ---------------------------------------------------------------------------
; Sonic's corkscrew animation
SonicFlipFrameCount:	equ	12

SonicFlipFrames:
        dc.b	$72,$73,$74,$75,$76,$77,$78,$79,$7A,$7B,$7C,$7D
        even

; ---------------------------------------------------------------------------

        include "_incObj/sub Sonic.asm"
        include "_incObj/sub Corkscrew.asm"
		include	"_anim/Sonic.asm"
        include "_incObj/sub SpinDash.asm"

; ---------------------------------------------------------------------------

SonicPlayer:
        jmp     (Player).l