; ===========================================================================
; ---------------------------------------------------------------------------
; Water slides subroutine
; ---------------------------------------------------------------------------

WaterSlides:
		lea	(v_player).w,a1				; load Sonic player object
		btst	#status_in_air_bit,obStatus(a1)		; is Sonic in air?
		bne.s	.exitWaterSlide				; if yes, ignore water slides

		move.w	obY(a1),d0				; get Sonic's Y-position
		add.w	d0,d0					; MJ: multiply by 2 (every 80 bytes switch from FG to BG)
		andi.w	#$F00,d0				; MJ: keep Y position within 800 pixels (in multiples of 80)
		move.w	obX(a1),d1				; MJ: load X position
		lsr.w	#7,d1					; MJ: divide X position by 80 (00 = 0, 80 = 1, etc)
		andi.w	#$7F,d1					; keep in range of $80 chunks horizontally
		add.w	d1,d0					; fuse with layout Y-position
		movea.l	(v_lvllayout_fg).w,a2			; FG layout in ROM
		move.b	(a2,d0.w),d0				; d0 = chunk ID Sonic is located in

		; --- look up this zone and act's slide record ---
		moveq	#0,d1
		move.b	(v_zone).w,d1				; current zone ID
		lsl.w	#2,d1					; longword index
		lea	(WaterSlide_ZonePtrs).l,a2
		movea.l	(a2,d1.w),a2				; zone's act table (or 0)
		cmpa.l	#0,a2					; does this zone have water slides?
		beq.s	.exitWaterSlide				; if not, exit

		moveq	#0,d1
		move.b	(v_act).w,d1				; current act number
		lsl.w	#2,d1					; longword index
		movea.l	(a2,d1.w),a2				; act's slide record (or 0)
		cmpa.l	#0,a2					; does this act have water slides?
		beq.s	.exitWaterSlide				; if not, exit

		move.w	(a2)+,d2				; number of chunk/speed pairs
		beq.s	.exitWaterSlide				; empty record, exit
		subq.w	#1,d2					; convert to dbeq counter

	.findChunk:
		cmp.b	(a2)+,d0				; is Sonic located in this slide chunk?
		dbeq	d2,.findChunk				; if not, repeat until match or list is finished
		bne.s	.exitWaterSlide				; no match found, exit
		move.b	(a2),d0					; d0 = slide speed paired with this chunk
		bra.s	LZSlide_SetDirection

; ---------------------------------------------------------------------------
.exitWaterSlide:
		tst.b	(f_slidemode).w				; was Sonic on a water slide this frame?
		beq.s	.return					; if not, branch
		move.w	#5,locktime(a1)				; lock D-Pad for 5 frames (prevent moving and detaching again for a while)
		clr.b	(f_slidemode).w				; clear water slide flag

	.return:
		rts						; return
; ===========================================================================

LZSlide_SetDirection:
		bclr	#status_xflip_bit,obStatus(a1)		; make Sonic face right
		move.b	d0,obInertia(a1)			; set speed as upper ground speed byte
		bpl.s	.setAnimation				; is slide speed to the left? if not, branch
		bset	#status_xflip_bit,obStatus(a1)		; make Sonic face left

	.setAnimation:
		clr.b	obInertia+1(a1)				; clear lower ground speed byte
		move.b	#id_Slide,obAnim(a1)			; use Sonic's "water slide" animation
		move.b	#1,(f_slidemode).w			; set water slide flag

		move.b	(v_vblank_byte).w,d0			; get current VBlank counter
		andi.b	#$1F,d0					; only play water sound every $20 frames
		bne.s	.return					; branch on other frames
		move.w	#sfx_Waterfall,d0			; set waterfall sound
		jsr	(QueueSound2).l				; play it

	.return:
		rts						; return
; End of function WaterSlides

; ===========================================================================
; ---------------------------------------------------------------------------
; Water slide data: per-zone pointers, then per-act records
; ---------------------------------------------------------------------------
WaterSlide_ZonePtrs:
		dc.l	0					; zone 0: GHZ (no water slides)
		dc.l	WaterSlide_LZActs			; zone 1: LZ (SBZ3 = act 3)
		dc.l	0					; zone 2: MZ
		dc.l	0					; zone 3: SLZ
		dc.l	0					; zone 4: SYZ
		dc.l	0					; zone 5: SBZ
		dc.l	0					; Ending
		dc.l	0					; Title

WaterSlide_LZActs:
		dc.l	WaterSlide_LZ				; act 0
		dc.l	WaterSlide_LZ				; act 1
		dc.l	WaterSlide_LZ				; act 2
		dc.l	WaterSlide_LZ				; act 3 (SBZ3)

; Record format: dc.w pair count, then one dc.b chunk ID, dc.b speed per pair.
; Speeds are multiplied by $100 (format XX00 in obInertia).
WaterSlide_LZ:
		dc.w	(WaterSlide_LZ_End-WaterSlide_LZ_Pairs)/2
WaterSlide_LZ_Pairs:
		dc.b	$05,  10,  $06,  10,  $09,  10,  $0A,  10
		dc.b	$FA, -10,  $FB, -10,  $FC, -10,  $FD, -10
		dc.b	$0B,  11,  $0C,  11,  $0D,  11,  $0E,  11
		dc.b	$15, -11,  $16, -11,  $F8, -11,  $F9, -11
		dc.b	$19, -12,  $1A, -12,  $1B, -12,  $1C, -12
		dc.b	$17, -11
WaterSlide_LZ_End:
		even
	if (*-WaterSlide_ZonePtrs)<>(8*4)+(4*4)+(21*2+2)+(WaterSlide_LZ_End-WaterSlide_LZ_End)
	endif
; ===========================================================================
