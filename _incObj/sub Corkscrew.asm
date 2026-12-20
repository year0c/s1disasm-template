SonicFlipFrameCount:	equ	12

SonicFlipFrames:
	dc.b	$72,$73,$74,$75,$76,$77,$78,$79,$7A,$7B,$7C,$7D
	even

; ===========================================================================
; ---------------------------------------------------------------------------
; Sonic_FlipAdvance
; Advances the flip angle. Call from airborne routines only.
; ---------------------------------------------------------------------------

Sonic_FlipAdvance:
	tst.b	flip_angle(a0)				; is a flip active?
	beq.s	.done					; if not, nothing to do
	move.b	flip_speed(a0),d0
	add.b	d0,flip_angle(a0)			; advance the angle
	bcc.s	.done					; no wrap, revolution not finished

	subq.b	#1,flips_remaining(a0)			; one revolution completed
	beq.s	.finish					; no turns left, end the flip
	tst.b	flip_angle(a0)				; did the angle wrap to exactly 0?
	bne.s	.done					; no, keep going
	move.b	#1,flip_angle(a0)			; 0 means "no flip", so keep the flip active
	bra.s	.done

.finish:
	clr.b	flip_angle(a0)				; flip finished
.done:
	rts
; ---------------------------------------------------------------------------
; Sonic_FlipSetRender
; Writes obRender from Sonic's facing combined with the flip bits in d3.
; Call with d3 = 0 for normal orientation.
; ---------------------------------------------------------------------------

Sonic_FlipSetRender:
	move.b	obStatus(a0),d2
	andi.b	#status_xflip,d2			; Sonic's facing
	eor.b	d3,d2					; combine facing with flip bits
	andi.b	#~(sprite_xflip|sprite_yflip),obRender(a0)
	or.b	d2,obRender(a0)
	rts
; ---------------------------------------------------------------------------
; Sonic_FlipFrameLookup
; Sets obFrame for the current flip_angle (12 frames per revolution), then
; updates the render bits. The sequence runs in reverse when the flip
; direction and Sonic's facing disagree, since the X-flip mirrors the sprite
; and would otherwise undo the reversal.
; ---------------------------------------------------------------------------

Sonic_FlipFrameLookup:
	moveq	#0,d1
	move.b	flip_angle(a0),d1
	mulu.w	#SonicFlipFrameCount,d1
	lsr.w	#8,d1					; frame index 0 to 11

	move.b	obStatus(a0),d2
	andi.b	#status_xflip,d2			; Sonic's facing (0 = right, 1 = left)
	move.b	flip_turned(a0),d3			; flip direction (0 = right, 1 = left)
	eor.b	d3,d2					; nonzero when they disagree
	beq.s	.setFrame				; same direction, use the forward sequence

	moveq	#SonicFlipFrameCount-1,d2
	sub.w	d1,d2
	move.w	d2,d1					; reversed index
.setFrame:
	lea	SonicFlipFrames(pc),a1
	move.b	(a1,d1.w),obFrame(a0)			; show the rotation frame
	moveq	#0,d3					; facing only, no extra flip bits
	bra.w	Sonic_FlipSetRender
; ---------------------------------------------------------------------------
; Sonic_FlipUpdate
; Advances the flip and updates the frame while it's active.
; When the flip ends, render bits return to Sonic's facing.
; ---------------------------------------------------------------------------

Sonic_FlipUpdate:
	tst.b	flip_angle(a0)				; is a flip active?
	beq.s	.done					; if not, leave the frame alone
	bsr.w	Sonic_FlipAdvance
	tst.b	flip_angle(a0)				; still active after advancing?
	beq.s	.ended
	bra.w	Sonic_FlipFrameLookup

.ended:
	moveq	#0,d3
	bsr.w	Sonic_FlipSetRender
.done:
	rts
; End of function Sonic_FlipAdvance