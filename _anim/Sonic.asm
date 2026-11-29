; ---------------------------------------------------------------------------
; Animation script - Sonic
; ---------------------------------------------------------------------------

; Macro to map an ID to a label while defining the offset table entries
sonani:		macro anim,{INTLABEL}
__LABEL__:	label	(*-Ani_Sonic)/2
		dc.w	anim-Ani_Sonic
		endm
; ---------------------------------------------------------------------------

Ani_Sonic:

id_Walk:	sonani	SonAni_Walk	; $00
id_Run:		sonani	SonAni_Run	; $01
id_Roll:	sonani	SonAni_Roll	; $02
id_Roll2:	sonani	SonAni_Roll2	; $03
id_Push:	sonani	SonAni_Push	; $04
id_Wait:	sonani	SonAni_Wait	; $05
id_Balance:	sonani	SonAni_Balance	; $06
id_LookUp:	sonani	SonAni_LookUp	; $07
id_Duck:	sonani	SonAni_Duck	; $08
id_Warp1:	sonani	SonAni_Blank	; $09
id_Warp2:	sonani	SonAni_Blank	; $0A
id_Warp3:	sonani	SonAni_Blank	; $0B
id_Warp4:	sonani	SonAni_Blank	; $0C
id_Stop:	sonani	SonAni_Stop	; $0D
id_Float1:	sonani	SonAni_Float	; $0E
id_Float2:	sonani	SonAni_Float2	; $0F
id_Spring:	sonani	SonAni_Spring	; $10
id_Hang:	sonani	SonAni_Hang	; $11
id_Leap1:	sonani	SonAni_Blank	; $12
id_Leap2:	sonani	SonAni_Blank	; $13
id_Surf:	sonani	SonAni_Blank	; $14
id_GetAir:	sonani	SonAni_Bubble	; $15
id_Burnt:	sonani	SonAni_Blank	; $16
id_Drown:	sonani	SonAni_Drown	; $17
id_Death:	sonani	SonAni_Death	; $18
id_Shrink:	sonani	SonAni_Blank	; $19
id_Hurt:	sonani	SonAni_Hurt	; $1A
id_Slide:	sonani	SonAni_Slide	; $1B
id_Null:	sonani	SonAni_Blank	; $1C
id_Float3:	sonani	SonAni_Float2	; $1D
id_Float4:	sonani	SonAni_Float2	; $1E
id_Balance2:	sonani	SonAni_Balance2	; $1F
id_SpinDash:	sonani	SonAni_Spindash	; $20

SonAni_Walk:	dc.b $FF, $F,$10,$11,$12,$13,$14, $D, $E,$FF
	even
SonAni_Run:	dc.b $FF,$2D,$2E,$2F,$30,$FF,$FF,$FF,$FF,$FF
	even
SonAni_Roll:	dc.b $FE,$3D,$41,$3E,$41,$3F,$41,$40,$41,$FF
	even
SonAni_Roll2:	dc.b $FE,$3D,$41,$3E,$41,$3F,$41,$40,$41,$FF
	even
SonAni_Push:	dc.b $FD,$48,$49,$4A,$4B,$FF,$FF,$FF,$FF,$FF
	even
SonAni_Wait:
	dc.b   5,  1,  1,  1,  1,  1,  1,  1,  1,  1,  1,  1,  1,  1,  1,  1
	dc.b   1,  1,  1,  1,  1,  1,  1,  1,  1,  1,  1,  1,  1,  1,  1,  2
	dc.b   3,  3,  3,  3,  3,  4,  4,  4,  5,  5,  5,  4,  4,  4,  5,  5
	dc.b   5,  4,  4,  4,  5,  5,  5,  4,  4,  4,  5,  5,  5,  6,  6,  6
	dc.b   6,  6,  6,  6,  6,  6,  6,  4,  4,  4,  5,  5,  5,  4,  4,  4
	dc.b   5,  5,  5,  4,  4,  4,  5,  5,  5,  4,  4,  4,  5,  5,  5,  6
	dc.b   6,  6,  6,  6,  6,  6,  6,  6,  6,  4,  4,  4,  5,  5,  5,  4
	dc.b   4,  4,  5,  5,  5,  4,  4,  4,  5,  5,  5,  4,  4,  4,  5,  5
	dc.b   5,  6,  6,  6,  6,  6,  6,  6,  6,  6,  6,  4,  4,  4,  5,  5
	dc.b   5,  4,  4,  4,  5,  5,  5,  4,  4,  4,  5,  5,  5,  4,  4,  4
	dc.b   5,  5,  5,  6,  6,  6,  6,  6,  6,  6,  6,  6,  6,  7,  8,  8
	dc.b   8,  9,  9,  9,$FE,  6
	even
SonAni_Balance:	dc.b   9,$CC,$CD,$CE,$CD,$FF
	even
SonAni_LookUp:	dc.b   5, $B, $C,$FE,  1
	even
SonAni_Duck:	dc.b   5,$4C,$4D,$FE,  1
	even
SonAni_Spindash:dc.b   0,$42,$43,$42,$44,$42,$45,$42,$46,$42,$47,$FF
	even
SonAni_Blink:	dc.b   1,  2,$FD,  0
	even
SonAni_GetUp:	dc.b   3, $A,$FD,  0
	even
SonAni_Balance2:dc.b   3,$C8,$C9,$CA,$CB,$FF
	even
SonAni_Stop:	dc.b   5,$D2,$D3,$D4,$D5,$FD,  0 ; halt/skidding animation
	even
SonAni_Float:	dc.b   7,$54,$59,$FF
	even
SonAni_Float2:	dc.b   7,$54,$55,$56,$57,$58,$FF
	even
SonAni_Spring:	dc.b $2F,$5B,$FD,  0
	even
SonAni_Hang:	dc.b   1,$50,$51,$FF
	even
SonAni_Dash2:	dc.b  $F,$43,$43,$43,$FE,  1
	even
SonAni_Dash3:	dc.b  $F,$43,$44,$FE,  1
	even
SonAni_Hang2:	dc.b $13,$6B,$6C,$FF
	even
SonAni_Bubble:	dc.b  $B,$5A,$5A,$11,$12,$FD,  0 ; breathe
	even
SonAni_DeathBW:	dc.b $20,$5E,$FF
	even
SonAni_Drown:	dc.b $20,$5D,$FF
	even
SonAni_Death:	dc.b $20,$5C,$FF
	even
SonAni_Hurt:	dc.b $40,$4E,$FF
	even
SonAni_Slide:	dc.b   9,$4E,$4F,$FF
	even
SonAni_Blank:	dc.b $77,  0,$FD,  0
	even
SonAni_Balance3:dc.b $13,$D0,$D1,$FF
	even
SonAni_Balance4:dc.b   3,$CF,$C8,$C9,$CA,$CB,$FE,  4
	even
SonAni_Lying:	dc.b   9,  8,  9,$FF
	even
SonAni_LieDown:	dc.b   3,  7,$FD,  0
	even