; ===========================================================================
; Object 08 - water splash
; ===========================================================================

Splash:
		moveq	#0,d0
		move.b	obRoutine(a0),d0
		move.w	Spla_Index(pc,d0.w),d1
		jmp	Spla_Index(pc,d1.w)
; ===========================================================================
Spla_Index:	dc.w Spla_Main-Spla_Index
		dc.w Spla_Display-Spla_Index
		dc.w Spla_Delete-Spla_Index
; ===========================================================================

Spla_Main:	; Routine 0
		addq.b	#2,obRoutine(a0)			; advance to Spla_Display
		move.l	#Map_Splash,obMap(a0)			; set mappings
		ori.b	#sprite_cam_field,obRender(a0)		; set to playfield-positioned mode
		move.w	#priority1,obPriority(a0)		; set sprite priority (above Sonic)
		move.b	#32/2,obActWid(a0)			; set display width
		move.w	#ArtTile_Water_Splash,obGfx(a0)		; set art tile
		move.w	(v_player+obX).w,obX(a0)		; copy X-position from Sonic

		move.b	#0,obAnim(a0)				; animation script 0 (Ani_Splash)
		move.b	#0,obPrevAni(a0)			; reset AnimateSprite's timer
		move.b	#0,obFrame(a0)				; start at frame 0
		move.b	#$FF,objoff_32(a0)			; invalid frame cache, forces the first art load
; ---------------------------------------------------------------------------

Spla_Display:	; Routine 2
		move.w	(v_waterpos1).w,obY(a0)			; copy Y-position from water height

		lea	(Ani_Splash).l,a1			; load splash animation script
		jsr	(AnimateSprite).l			; advance animation (increases obRoutine on finish)

		moveq	#0,d0
		move.b	obFrame(a0),d0
		cmp.b	objoff_32(a0),d0			; has the frame changed?
		beq.s	.display				; if not, skip the art load
		move.b	d0,objoff_32(a0)			; cache the current frame

		lea	SplashDynPLC(pc),a2			; a2 = DPLC table base
		move.l	#Art_Splash,d6				; source art
		move.w	#ArtTile_Water_Splash*tile_size,d4	; destination VRAM tile
		jsr	(LoadDynPLC).l				; stream this frame's art

	.display:
		jmp	(DisplaySprite).l			; display water surface
; ---------------------------------------------------------------------------

Spla_Delete:	; Routine 4
		DeleteObject			; delete when animation is complete
        rts
; ===========================================================================

Ani_Splash: include "_anim/Water Splash.asm"
	even
SplashDynPLC:   include "_maps/Water Splash - Dynamic Gfx Script.asm"
	even
Art_Splash:	binclude	"artunc/Water Splash.unc"
	even
Map_Splash:	include "_maps/Water Splash.asm"
