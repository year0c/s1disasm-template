; ===========================================================================
; ---------------------------------------------------------------------------
; Indices stored in obPriority; each is a byte offset into v_spritequeue
; ---------------------------------------------------------------------------

priority0:		equ $000
priority1:		equ $080
priority2:		equ $100
priority3:		equ $180
priority4:		equ $200
priority5:		equ $280
priority6:		equ $300
priority7:		equ $380

; ===========================================================================
; ---------------------------------------------------------------------------
; Subroutine to display a sprite/object, when a0 is the object RAM
; ---------------------------------------------------------------------------

DisplaySprite:
		lea	(v_spritequeue).w,a1		; load base sprite queue address
		adda.w	obPriority(a0),a1		; get target sprite queue

DSpr_Loop:
		move.w	(a1),d0			; get sprite queue's entry count
		addq.b	#2,d0			; calculate next count; $80 means full
		bmi.s	DSpr_NextLayer		; if next count reached $80, try next layer
		move.w	d0,(a1)			; set new sprite queue entry count
		adda.w	(a1),a1			; get address of the next queue entry
		move.w	a0,(a1)			; insert RAM address for object into queue
		rts

DSpr_NextLayer:
		cmpa.w	#v_spritequeue+($80*7),a1	; is this the last sprite queue?
		beq.s	DSpr_Full			; if yes, the queue is full
		adda.w	#$80,a1			; advance to the next lower-priority layer
		bra.s	DSpr_Loop

DSpr_Full:
		rts
; End of function DisplaySprite

; ===========================================================================
; ---------------------------------------------------------------------------
; Subroutine to display a 2nd sprite/object, when a1 is the object RAM
; ---------------------------------------------------------------------------

; DisplaySprite1: <-- old misnomer
DisplaySprite2:
		lea	(v_spritequeue).w,a2		; load base sprite queue address
		adda.w	obPriority(a1),a2		; get target sprite queue

DSpr2_Loop:
		move.w	(a2),d0			; get sprite queue's entry count
		addq.b	#2,d0			; calculate next count; $80 means full
		bmi.s	DSpr2_NextLayer		; if next count reached $80, try next layer
		move.w	d0,(a2)			; set new sprite queue entry count
		adda.w	(a2),a2			; get address of the next queue entry
		move.w	a1,(a2)			; insert RAM address for object into queue
		rts

DSpr2_NextLayer:
		cmpa.w	#v_spritequeue+($80*7),a2	; is this the last sprite queue?
		beq.s	DSpr2_Full			; if yes, the queue is full
		adda.w	#$80,a2			; advance to the next lower-priority layer
		bra.s	DSpr2_Loop

DSpr2_Full:
		rts
; End of function DisplaySprite2

; ===========================================================================
; ---------------------------------------------------------------------------
; Subroutine to display a sprite/object, when a0 is the object RAM
; and d0 is already priority*$80
; ---------------------------------------------------------------------------

DisplaySprite3:
		lea	(v_spritequeue).w,a1			; load base sprite queue address
		adda.w	d0,a1					; add precalculated queue offset from d0
		move.w	(a1),d0					; get sprite queue's entry count
		addq.b	#2,d0					; increase count by another entry (word)
		bmi.s	DSpr3_Full				; if byte value went to $80, queue is full
		move.w	d0,(a1)					; set new sprite queue's entry count
		move.w	a0,(a1,d0.w)				; insert RAM address for object to queue

DSpr3_Full:
		rts
; End of function DisplaySprite3