; ===========================================================================
; ---------------------------------------------------------------------------
; Object 38 - shield and invincibility stars
; ---------------------------------------------------------------------------

ShieldItem:
		moveq	#0,d0
		move.b	obRoutine(a0),d0
		move.w	Shi_Index(pc,d0.w),d1
		jmp	Shi_Index(pc,d1.w)
; ===========================================================================
Shi_Index:	dc.w Shi_Main-Shi_Index
		dc.w Shi_Shield-Shi_Index
; ===========================================================================

Shi_Main:	; Routine 0
		addq.b	#2,obRoutine(a0)			; advance to Shi_Shield
		move.l	#Map_Shield,obMap(a0)			; set shield mappings
		move.b	#sprite_cam_field,obRender(a0)		; set playfield-positioning mode
		move.w	#priority1,obPriority(a0)			; set sprite priority (above Sonic)
		move.b	#32/2,obActWid(a0)			; set sprite display width
		move.w	#ArtTile_Shield,obGfx(a0)		; shield-specific art tile
; ===========================================================================

Shi_Shield:	; Routine 2
		tst.b	(v_invinc).w				; has Sonic gained invincibility after already having a shield?
		bne.s	.hide					; if yes, hide shield sprite
		tst.b	(v_shield).w				; has Sonic lost the shield?
		beq.s	.delete					; if yes, delete it

		move.w	(v_player+obX).w,obX(a0)		; keep copying Sonic's X-position
		move.w	(v_player+obY).w,obY(a0)		; keep copying Sonic's Y-position
		move.b	(v_player+obStatus).w,obStatus(a0)	; keep Sonic's status flags for rendering
		lea	(Ani_Shield).l,a1			; load shield animation script
		jsr	(AnimateSprite).l			; keep animating shield
		moveq	#0,d0
		move.b	obFrame(a0),d0				; load zero-extended frame index
		cmp.b	objoff_32(a0),d0				; has the frame changed?
		beq.s	.display
		move.b	d0,objoff_32(a0)				; cache the current frame
		lea	ShieldDynPLC(pc),a2
		move.l	#Art_Shield,d6
		move.w	#ArtTile_Shield*tile_size,d4
		jsr	(LoadDynPLC).l
    .display:
		jmp	(DisplaySprite).l

	.hide:
		rts						; hide shield sprite but don't delete it

	.delete:
		DeleteObject			; delete shield object
        rts

Ani_Shield:		include	"_anim/Shield.asm"
ShieldDynPLC:	include "_maps/Shield - Dynamic Gfx Script.asm"