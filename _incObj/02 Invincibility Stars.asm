; ===========================================================================
; Object - invincibility Stars
; ===========================================================================

InvStarsItem:
		moveq	#0,d0
		move.b	obRoutine(a0),d0
		move.w	InvStars_Index(pc,d0.w),d1
		jmp	InvStars_Index(pc,d1.w)
; ===========================================================================
InvStars_Index:
		dc.w InvStars_Init-InvStars_Index
		dc.w InvStars_Main-InvStars_Index

stars_lag:	equ objoff_30
; ===========================================================================

InvStars_Init:	; Routine 0
		addq.b	#2,obRoutine(a0)			; advance to InvStars_Main
		move.l	#Map_Invincibility,obMap(a0)	; set invincibility-star mappings
		move.b	#sprite_cam_field,obRender(a0)		; set playfield-positioning mode
		move.w	#priority1,obPriority(a0)		; set sprite priority (above Sonic)
		move.b	#32/2,obActWid(a0)			; set sprite display width
		move.w	#ArtTile_Invincibility,obGfx(a0)	; set stars-specific art tile
		rts
; ===========================================================================

InvStars_Main:	; Routine 2
		tst.b	(v_invinc).w				; has invincibility run out?
		beq.w	InvStars_Delete			; if yes, delete stars object

		move.w	(v_trackpos).w,d0			; get index value for tracking data
		move.b	obAnim(a0),d1				; get stars animation ID (1-4)
		subq.b	#1,d1					; make it 0-based

		lsl.b	#3,d1					; multiply animation ID by 8
		move.b	d1,d2
		add.b	d1,d1
		add.b	d2,d1					; multiply by 3
		addq.b	#4,d1					; advance to next recorded position array index
		sub.b	d1,d0					; d0 = base index for animation ID

		; This makes stars effectively only update position every 6 frames to create a small jitter effect
		move.b	stars_lag(a0),d1			; get previous lag value
		sub.b	d1,d0					; subtract lag value to use earlier tracking data to create trail
		addq.b	#4,d1					; increment lag value to previous recording array index
		cmpi.b	#6*4,d1					; has lag value exceeded limit? (=$18)
		blo.s	.updateLag				; if not, branch
		moveq	#0,d1					; reset lag value

	.updateLag:
		move.b	d1,stars_lag(a0)			; update lag value for next run

		lea	(v_tracksonic).w,a1			; load Sonic's recorded position data array (each entry is 4 bytes, a word per X/Y)
		lea	(a1,d0.w),a1				; go to desired recorded position
		move.w	(a1)+,obX(a0)				; set new X-position
		move.w	(a1)+,obY(a0)				; set new Y-position
		move.b	(v_player+obStatus).w,obStatus(a0)	; keep Sonic's status flags for rendering
		lea	(Ani_InvincibilityStars).l,a1			; load stars animation script (bundled with shield animations)
		jsr	(AnimateSprite).l			; keep animating stars
		cmpi.b	#1,obAnim(a0)				; is this the first invincibility object?
		bne.s	.notfirst				; if not, don't spam the VDP with extra DMA transfers
		moveq	#0,d0
		move.b	obFrame(a0),d0			; zero-extended frame index (0-3)
		cmp.b	objoff_32(a0),d0
		beq.s	.display
		move.b	d0,objoff_32(a0)
		lea	StarDynPLC(pc),a2
		move.l	#Art_Stars,d6
		move.w	#ArtTile_Invincibility*tile_size,d4
		jsr	(LoadDynPLC).l
		bra.s	.display				; draw sprite
    .notfirst:
		move.b	(v_starsobj1+obFrame).w,obFrame(a0)	; borrow frame from first invincibility object
    .display:
		jmp	(DisplaySprite).l			; keep displaying stars
; ===========================================================================

InvStars_Delete:
		jmp	(DeleteObject).l			; delete invincibility stars object


StarDynPLC:	include "_maps/Invincibility Stars - Dynamic Gfx Script.asm"