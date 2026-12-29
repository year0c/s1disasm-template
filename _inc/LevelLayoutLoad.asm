; ===========================================================================
; ---------------------------------------------------------------------------
; Subroutine to load basic level data
; ---------------------------------------------------------------------------

LevelDataLoad:
	; --- Load Level Header ---
		moveq	#0,d0					; clear d0
		move.b	(v_zone).w,d0				; get zone ID to load
		lsl.w	#4,d0					; multiply by $10 (size per level header entry)
		lea	(LevelHeaders).l,a2			; load level header data
		lea	(a2,d0.w),a2				; advance to level header for current zone
		move.l	a2,-(sp)				; remember header address for later
		addq.l	#4,a2					; skip 1st PLC and level gfx entry (handled in GM_Level)

	; --- 16x16 Block Mappings ---
		move.l	(a2)+,(v_rom_blocks).w			; set ROM Blk16 pointer

	; --- 128x128 Chunk Mappings ---
		movea.l	(a2)+,a0				; get 128x128 chunk data pointer from level header
		lea	(v_128x128).l,a1			; set target RAM buffer for 128x128 mappings
		bsr.w	PLC_Decompressor					; decompress Kosinski-compressed chunk data to buffer

	; --- Level Layout (FG/BG) ---
		bsr.w	LevelLayoutLoad				; load FG and BG layout

	; --- Music (unused) ---
		move.w	(a2)+,d0				; load music (unused)

	; --- Palette ---
		move.w	(a2),d0					; load palette ID
		andi.w	#$FF,d0					; only use lower byte (palette ID is duplicated in headers)

		cmpi.w	#id_LZ_act4,(v_zone_act).w		; is level SBZ3 (LZ4)?
		bne.s	.notSBZ3				; if not, branch
		moveq	#palid_SBZ3,d0				; use SB3 palette instead
	.notSBZ3:
		cmpi.w	#id_SBZ_act2,(v_zone_act).w		; is level SBZ2?
		beq.s	.isSBZorFZ				; if yes, branch
		cmpi.w	#id_FZ,(v_zone_act).w			; is level FZ?
		bne.s	.normalpal				; if not, branch
	.isSBZorFZ:
		moveq	#palid_SBZ2,d0				; use SBZ2/FZ palette instead
	.normalpal:
		bsr.w	PalLoad_Fade				; load specified palette into fade-in buffer

	; --- 2nd PLC ---
		movea.l	(sp)+,a2				; restore base level header pointer
		addq.w	#4,a2					; advance to 2nd PLC entry
		moveq	#0,d0
		move.b	(a2),d0					; load 2nd PLC entry from level headers
		beq.s	.skipPLC				; if 2nd PLC is 0 (i.e. the ending sequence), branch
		bsr.w	AddPLC					; load secondary pattern load cues
	.skipPLC:
		rts
; End of function LevelDataLoad

; ===========================================================================
; ---------------------------------------------------------------------------
; Level layout loading subroutine
; ---------------------------------------------------------------------------

LevelLayoutLoad:
		lea	(v_lvllayout).w,a3			; clear the foreground buffer only
		move.w	#(v_lvllayout_end-v_lvllayout)/4-1,d1
		moveq	#0,d0
	.clear:
		move.l	d0,(a3)+
		dbf	d1,.clear

		lea	(v_lvllayout).w,a3			; load foreground into RAM
		moveq	#0,d1					; FG is the first long of each act
		bsr.w	LevelLayoutLoad2
		moveq	#4,d1					; BG is the second long of each act (stored as ROM pointer)
		bra.w	LevelLayoutLoad2

; ---------------------------------------------------------------------------
; d1 = plane offset in Level_Index (0 = FG, 4 = BG)
; a3 = destination RAM buffer (FG only)
; ---------------------------------------------------------------------------

LevelLayoutLoad2:
		move.w	(v_zone_act).w,d0
		cmpi.b	#id_Title,(v_gamemode).w		; is this the title screen?
		bne.s	.notTitle
		move.w	#(id_EndZ<<8)+act4,d0			; use EndZ/act4 (title layout)
	.notTitle:
		lsl.b	#6,d0					; act in bits 6-7 of the low byte
		lsr.w	#3,d0					; d0 = zone*32 + act*8
		add.w	d1,d0					; select FG or BG entry
		lea	(Level_Index).l,a1
		move.l	(a1,d0.w),d0				; 4-byte offset relative to Level_Index
		lea	(a1,d0.l),a1				; a1 = this plane's layout header in ROM

		tst.w	d1					; is this the background plane?
		beq.s	.fg					; if not, branch
		move.l	a1,(v_lvllayoutbg_rom).w		; store ROM pointer to BG layout header
		moveq	#0,d0
		move.b	(a1)+,d0				; width-1 (in chunks)
		addq.w	#1,d0
		move.w	d0,(v_lvllayoutbg_w).w			; store width
		moveq	#0,d0
		move.b	(a1)+,d0				; height-1 (in chunks)
		addq.w	#1,d0
		move.w	d0,(v_lvllayoutbg_h).w			; store height
		rts

	.fg:
		moveq	#0,d1
		moveq	#0,d2
		move.b	(a1)+,d1				; width-1 (in tiles)
		move.b	(a1)+,d2				; height-1 (in rows)
		move.l	d1,d5
		addq.l	#1,d5					; d5 = width in tiles
		moveq	#0,d3
		move.w	#$80,d3
		divu.w	d5,d3					; repeat count = $80 / width
		subq.w	#1,d3

	.row:
		movea.l	a3,a0
		move.w	d3,d4
	.repeat:
		move.l	a1,-(sp)
		move.w	d1,d0
	.tile:
		move.b	(a1)+,(a0)+
		dbf	d0,.tile
		movea.l	(sp)+,a1				; repeat the row across the $80 columns
		dbf	d4,.repeat
		lea	(a1,d5.w),a1				; advance to next source row
		lea	layout_row(a3),a3			; next RAM row ($100 bytes)
		dbf	d2,.row
		rts
; End of function LevelLayoutLoad2
