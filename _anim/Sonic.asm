; ---------------------------------------------------------------------------
; Animation script - Sonic
; ---------------------------------------------------------------------------

; Macro to map an ID to a label while defining the offset table entries
sonani:		macro anim,{INTLABEL}
__LABEL__:	label	(*-Ani_Sonic)/2
		dc.w	anim-Ani_Sonic
		endm

Ani_Sonic:

id_Walk:	sonani	SonAni_Walk	; $00
id_Run:		sonani	SonAni_Run	; $01
id_Roll:	sonani	SonAni_Roll	; $02
id_Roll2:	sonani	SonAni_Roll	; $03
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
id_Float2:	sonani	SonAni_Float	; $0F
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
id_Float3:	sonani	SonAni_Float	; $1D
id_Float4:	sonani	SonAni_Float	; $1E
id_Balance2:	sonani	SonAni_Balance2	; $1F
id_SpinDash:	sonani	SonAni_Spindash	; $20
id_Figure8:	sonani	SonAni_Figure8	; $21

SonAni_Walk:	dc.b $FF, 9, $A, $B, $C, 7, 8,afEnd
	even
SonAni_Run:	    dc.b $FF,$1F,$20,$21,$22,afEnd,afEnd,afEnd,afEnd,afEnd
	even
SonAni_Figure8:	dc.b $FF,$5F,$60,$61,$62,afEnd,afEnd,afEnd,afEnd,afEnd
	even
SonAni_Roll:	dc.b $FE,$2F,$33,$30,$33,$31,$33,$32,$33,afEnd
	even
SonAni_Push:	dc.b $FD,$3A,$3B,$3C,$3D,afEnd,afEnd,afEnd,afEnd,afEnd
	even
SonAni_Wait:    
    dc.b $23,  1,  1,  1,  1,  1,  1,  1,  1,  1
    dc.b   1,  1,  1,  3,  2,  2,  2,  3,  4,  afBack, 2
	even
SonAni_Balance:	dc.b  $F,$54,$55,$56,$57,afEnd
	even
SonAni_LookUp:	dc.b   5,  5,  6,  afBack, 1
	even
SonAni_Duck:	dc.b   5,$3E,$3F,  afBack, 1
	even
SonAni_Spindash:dc.b   0,$34,$35,$34,$36,$34,$37,$34,$38,$34,$39,afEnd
	even
SonAni_Balance2:dc.b  $F,$58,$59,$5A,$5B,afEnd
	even
SonAni_Stop:	dc.b   5,$5C,$5D,$5C,$5E,afChange, 0 ; halt/skidding animation
	even
SonAni_Float:	dc.b   7,$46,$47,$48,$49,$4A,$4B,$4C,$4D,afEnd
	even
SonAni_Spring:	dc.b $2F,$4F,afChange, 0
	even
SonAni_Hang:	dc.b   1,$42,$43,afEnd
	even
SonAni_Hang2:	dc.b $13,$44,$45,afEnd
	even
SonAni_Bubble:	dc.b  $B,$4E,$4E, $B, $C,afChange, 0 ; breathe
	even
SonAni_Drown:	dc.b $20,$51,afEnd
	even
SonAni_Death:	dc.b $20,$50,afEnd
	even
SonAni_Hurt:	dc.b $40,$40,afEnd
	even
SonAni_Slide:	dc.b   9,$40,$41,afEnd
	even
SonAni_Blank:	dc.b $77,  0,afChange, 0
	even