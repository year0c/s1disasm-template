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
; Subroutine to load an uncompressed level layout
; ---------------------------------------------------------------------------

LevelLayoutLoad:
		; Clear the shared FG/BG layout buffer.
		lea	(v_lvllayout).w,a3
		move.w	#bytesToLcnt(v_lvllayout_end-v_lvllayout),d1
		moveq	#0,d0

.clearLayout:
		move.l	d0,(a3)+
		dbf	d1,.clearLayout

		; Load foreground and background layouts.
		lea	(v_lvllayout).w,a3
		moveq	#0,d1				; FG index offset
		bsr.w	LevelLayoutLoadPlane

		lea	(v_lvllayout_bg).w,a3
		moveq	#2,d1				; BG index offset
		bsr.w	LevelLayoutLoadPlane
		rts
; End of function LevelLayoutLoad

; ---------------------------------------------------------------------------
; Load one uncompressed layout plane.
;
; Input:
;   a3 = destination base
;   d1 = layout index offset (0 for FG, 2 for BG)
; ---------------------------------------------------------------------------

LevelLayoutLoadPlane:
		; Find this zone/act's layout entry.
		move.w	(v_zone_act).w,d0
		lsl.b	#6,d0
		lsr.w	#5,d0

		move.w	d0,d2
		add.w	d0,d0
		add.w	d2,d0
		add.w	d1,d0

		lea	(Level_Index).l,a1
		move.w	(a1,d0.w),d0
		lea	(a1,d0.w),a1

		; Read layout dimensions.
		moveq	#0,d1
		moveq	#0,d2
		move.b	(a1)+,d1			; width in tiles
		move.b	(a1)+,d2			; height in tiles

		; Calculate how many times each packed row is copied.
        move.l  d1,d5
        addq.l  #1,d5                  ; row width: 1..256
        moveq   #0,d3
        move.w  #$100,d3               ; row capacity: 256 bytes
        divu.w  d5,d3                  ; copies = 256 / width
        subq.w  #1,d3                  ; DBF count

.layoutRow:
		movea.l	a3,a0
		move.w	d3,d4

.copyRow:
		move.l	a1,-(sp)
		move.w	d1,d0

.copyTile:
		move.b	(a1)+,(a0)+
		dbf	d0,.copyTile

		movea.l	(sp)+,a1
		dbf	d4,.copyRow

		lea	(a1,d5.w),a1
		lea	$100(a3),a3			; next row of this plane
		dbf	d2,.layoutRow
		rts
; End of function LevelLayoutLoadPlane
