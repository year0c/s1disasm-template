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
		move.w	#(chunk_size_128*$100)/2-1,d0		; number of words to copy (full 128x128 buffer)
.copyChunks:
		move.w	(a0)+,(a1)+				; copy uncompressed chunk data to RAM
		dbf	d0,.copyChunks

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
		move.w	(v_zone_act).w,d0			; get current zone and act
		cmpi.b	#id_Title,(v_gamemode).w		; is this the title screen?
		bne.s	.notTitle				; if not, branch
		move.w	#(id_EndZ<<8)+act4,d0			; use EndZ/act4 (title BG layout)
    .notTitle:
		lsl.b	#6,d0					; shift only act byte
		lsr.w	#5,d0					; d0 = pointer for current level in Level_Index
		lea	(Level_Index).l,a1			; get layout index
		move.w	(a1,d0.w),d0				; advance to desired layout pointer in index
		lea	(a1,d0.w),a1				; a1 = uncompressed layout data

		moveq	#0,d1
		moveq	#0,d2
		move.b	(a1)+,d1				; width-1 (in tiles)
		move.b	(a1)+,d2				; height-1 (in rows)

		lea	(v_lvllayout).w,a3			; clear the whole buffer first,
		move.w	#(v_lvllayout_end-v_lvllayout)/4-1,d0	; since small layouts leave rows unused
		moveq	#0,d3
    .clear:
		move.l	d3,(a3)+
		dbf	d0,.clear
		lea	(v_lvllayout).w,a3

    .row:
		movea.l	a3,a0					; FG destination for this row
		move.w	d1,d0
    .fgTile:
		move.b	(a1)+,(a0)+				; copy FG tiles
		dbf	d0,.fgTile

		lea	layout_row_interlaced(a3),a0		; BG destination (interlaced $80 bytes below FG)
		move.w	d1,d0
    .bgTile:
		move.b	(a1)+,(a0)+				; copy BG tiles
		dbf	d0,.bgTile

		lea	layout_row(a3),a3			; next row ($100 bytes)
		dbf	d2,.row
		rts
; End of function LevelLayoutLoad
