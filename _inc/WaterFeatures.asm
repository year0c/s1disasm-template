; ===========================================================================
; ---------------------------------------------------------------------------
; Subroutine to do special water effects in zones with water
; ---------------------------------------------------------------------------

WaterFeatures:
		tst.b	(f_water).w				; does this level have water at all?
		beq.w	.return					; if not, do nothing

	if Revision<>0
		tst.b	(f_nobgscroll).w			; is Sonic drowning?
		bne.s	.setWaterHeight				; if yes, skip other effects
	endif
		cmpi.b	#6,(v_player+obRoutine).w		; has Sonic just died?
		bhs.s	.setWaterHeight				; if yes, skip other effects

		moveq	#0,d0
		move.b	(v_zone).w,d0				; current zone ID
		lea	ZoneFeatures(pc),a1
		move.b	(a1,d0.w),d0				; this zone's feature flags
		btst	#ZFB_WINDTUNNEL,d0			; does this zone have wind tunnels?
		beq.s	.noWindTunnels				; if not, skip
		bsr.w	WindTunnels				; run wind tunnels

	.noWindTunnels:
		moveq	#0,d0					; reload flags (WindTunnels may clobber d0/a1)
		move.b	(v_zone).w,d0
		lea	ZoneFeatures(pc),a1
		move.b	(a1,d0.w),d0
		btst	#ZFB_WATERSLIDE,d0			; does this zone have water slides?
		beq.s	.dynamicWater				; if not, skip
		bsr.w	WaterSlides				; run water slides

.dynamicWater:
		bsr.w	DynamicWater				; run dynamic water height for this zone (if it has one)

.setWaterHeight:
		clr.b	(f_wtr_state).w				; clear "screen is completely underwater" flag
		moveq	#0,d0					; clear d0 for word-sized water height
		move.b	(v_oscillate+2).w,d0			; get first entry in oscillatory values (frequency = 2; middle value = $10)
		lsr.w	#1,d0					; divide by 2
		add.w	(v_waterpos2).w,d0			; add internal water height without surface sway
		move.w	d0,(v_waterpos1).w			; set water height including surface sway

		move.w	(v_waterpos1).w,d0			; get water height including surface sway again
		sub.w	(v_screenposy).w,d0			; subtract current camera Y-position
		bhs.s	.checkWaterVisible			; if water is below top of screen, branch
		tst.w	d0					; check result again (redundant)
		bpl.s	.checkWaterVisible			; if water is below top of screen, branch
		move.b	#223,(v_hblank_line).w			; HBlank interrupt every 224 scanlines (starts at 0)
		move.b	#1,(f_wtr_state).w			; set screen is all underwater

	.checkWaterVisible:
		cmpi.w	#223,d0					; is water within 223 pixels of top of screen?
		blo.s	.setHBlankLine				; if yes, branch
		move.w	#223,d0					; HBlank interrupt every 224 scanlines (starts at 0)

	.setHBlankLine:
		move.b	d0,(v_hblank_line).w			; set chosen HBlank trigger scanline for swapping to underwater palette

	.return:
		rts						; return
; End of function WaterFeatures


; ===========================================================================
; ---------------------------------------------------------------------------
; Default water heights per zone and act (loaded in GM_Level)
; 4 words per zone (acts 0-3), $FFFF = no water for that act
; ---------------------------------------------------------------------------
WaterHeight:
		dc.w $400,$FFFF,$FFFF,$FFFF	    ; zone 0: GHZ (act 1 has water; acts 2-3 dry)
		dc.w $B8,$328,$900,$228		; zone 1: LZ
		dc.w $FFFF,$FFFF,$FFFF,$FFFF	; zone 2: MZ
		dc.w $FFFF,$FFFF,$FFFF,$FFFF	; zone 3: SLZ
		dc.w $FFFF,$FFFF,$FFFF,$FFFF	; zone 4: SYZ
		dc.w $FFFF,$FFFF,$FFFF,$FFFF	; zone 5: SBZ
		even

; ===========================================================================
; ---------------------------------------------------------------------------
; Feature flags per zone, same row order as Level_Index (zone ID = row index)
; ---------------------------------------------------------------------------
ZFB_WINDTUNNEL	equ	0				; bit: zone has wind tunnels
ZFB_WATERSLIDE	equ	1				; bit: zone has water slides

ZoneFeatures:
		dc.b	0					; id_GHZ
		dc.b	(1<<ZFB_WINDTUNNEL)|(1<<ZFB_WATERSLIDE)	; id_LZ (includes SBZ3)
		dc.b	0					; id_MZ
		dc.b	0					; id_SLZ
		dc.b	0					; id_SYZ
		dc.b	0					; id_SBZ
		dc.b	0					; Ending
		dc.b	0					; Title
		even
	if (*-ZoneFeatures)<>8
		error "ZoneFeatures must have one entry per Level_Index zone row"
	endif

; ===========================================================================
; ---------------------------------------------------------------------------
; Dynamic water height routines per act
; ---------------------------------------------------------------------------

DynamicWater:
		moveq	#0,d0					; clear d0
		move.b	(v_zone).w,d0				; get current zone ID
		lsl.w	#2,d0					; multiply by 4 for longword-based indexing
		lea	(DynWater_ZonePtrs).l,a1		; load the per-zone table
		movea.l	(a1,d0.w),a1				; get this zone's act table (or 0 if it has none)
		cmpa.l	#0,a1					; does this zone have dynamic water?
		beq.s	.moveWater				; if not, only approach the target height

		moveq	#0,d0					; clear d0
		move.b	(v_act).w,d0				; get current act number
		lsl.w	#2,d0					; multiply by 4 for longword-based indexing
		movea.l	(a1,d0.w),a1				; get the routine for this zone and act
		jsr	(a1)					; execute dynamic water for this zone and act

.moveWater:
		moveq	#0,d1					; clear d1
		move.b	(f_water).w,d1				; get water enabled flag
		move.w	(v_waterpos3).w,d0			; get target water height
		sub.w	(v_waterpos2).w,d0			; subtract actual water height
		beq.s	.return					; if water level is correct, branch
		bhs.s	.updateWaterHeight			; if water level is too high, branch
		neg.w	d1					; set water to move up instead

	.updateWaterHeight:
		add.w	d1,(v_waterpos2).w			; move water height up/down

	.return:
		rts						; return

; ===========================================================================
DynWater_ZonePtrs:
		dc.l	DynWater_GHZActs			; zone 0: GHZ
		dc.l	DynWater_LZActs				; zone 1: LZ
		dc.l	0					; zone 2: MZ
		dc.l	0					; zone 3: SLZ
		dc.l	0					; zone 4: SYZ
		dc.l	0					; zone 5: SBZ
		dc.l	0					; Ending
		dc.l	0					; Title
	if (*-DynWater_ZonePtrs)<>(8*4)
		error "DynWater_ZonePtrs must have one entry per zone"
	endif

DynWater_GHZActs:
		dc.l	DynWater_GHZ1				; act 0: GHZ Act 1
		dc.l	DynWater_None				; act 1: no water
		dc.l	DynWater_None				; act 2: no water
		dc.l	DynWater_None				; act 3: unused

DynWater_LZActs:
		dc.l	DynWater_LZ1				; act 0: Labyrinth Zone Act 1
		dc.l	DynWater_LZ2				; act 1: Labyrinth Zone Act 2
		dc.l	DynWater_LZ3				; act 2: Labyrinth Zone Act 3
		dc.l	DynWater_SBZ3				; act 3: Scrap Brain Zone Act 3 (LZ act 4)

; ===========================================================================
; ---------------------------------------------------------------------------
; Dynamic Water Heights - Green Hill Zone Act 1
; ---------------------------------------------------------------------------

DynWater_GHZ1:
		move.w	#$400,(v_waterpos3).w			; target height for GHZ1 (matches WaterHeight)
		rts

; ===========================================================================
; ---------------------------------------------------------------------------
; Dynamic Water Heights - Labyrinth Zone Act 1
; ---------------------------------------------------------------------------

DynWater_LZ1:
		move.w	(v_screenposx).w,d0			; get current camera X-position

		move.b	(v_wtr_routine).w,d2			; get current dynamic water routine
		bne.s	DynWater_LZ1_Routine1			; if not set to routine 0, branch

DynWater_LZ1_Routine0:
		move.w	#$B8,d1					; set water height to top area near beginning of level

		cmpi.w	#$600,d0				; has the screen passed the first door?
		blo.s	.setWaterTarget				; if not, branch to keep water in place
		move.w	#$108,d1				; otherwise, lower the water for the next hill with the "three Burrobots"

		cmpi.w	#$200,(v_player+obY).w			; is Sonic taking the secret shortcut top path?
		blo.s	.secretTopPath				; if yes, branch to perform the top path events instead

		cmpi.w	#$C00,d0				; has the screen passed the area with two lifting platforms and a spiked chain?
		blo.s	.setWaterTarget				; if not, branch
		move.w	#$318,d1				; otherwise, lower the water for the first conveyor belt area

		cmpi.w	#$1080,d0				; has the screen passed the very bottom tunnel door?
		blo.s	.setWaterTarget				; if not, branch
		move.b	#$80,(f_switch+5).w			; otherwise, set bit 7 in switch 5 (forces the door to close after, see FBlock_LZSmallDoor_Close)
		move.w	#$5C8,d1				; lower the water to the very bottom for a shallow tunnel

		cmpi.w	#$1380,d0				; has the screen reached the red spring for the vertical shaft?
		blo.s	.setWaterTarget				; if not, branch
		move.w	#$3A8,d1				; otherwise, rise the water for the second conveyor belt area

		cmp.w	(v_waterpos2).w,d1			; has the water reached that height yet?
		bne.s	.setWaterTarget				; if not, branch
		move.b	#1,(v_wtr_routine).w			; set to DynWater_LZ1_Routine1 (prevents water dropping back down if Sonic moves back)

	.setWaterTarget:
		move.w	d1,(v_waterpos3).w			; set target water height
		rts						; return
; ---------------------------------------------------------------------------

.secretTopPath:
		cmpi.w	#$C80,d0				; has the screen passed the spikes & burrow bot?
		blo.s	.setWaterTarget				; if not, branch
		move.w	#$E8,d1					; move the water height uo

		cmpi.w	#$1500,d0				; has the screen reached the end of the tunnel (door made of blocks)?
		blo.s	.setWaterTarget				; if not, branch
		move.w	#$108,d1				; set water height for the final exit
		bra.s	.setWaterTarget				; continue to set the water height destination
; ===========================================================================

DynWater_LZ1_Routine1:
		subq.b	#1,d2					; is it set to routine 2?
		bne.s	.return					; if yes, branch (no more water heights events)

		cmpi.w	#$2E0,(v_player+obY).w			; has Sonic's Y position reached the tunnel full of corks yet?
		bhs.s	.return					; if not, branch
		move.w	#$3A8,d1				; keep water height at bottom of the second conveyor belts

		cmpi.w	#$1300,d0				; has the screen crossed into the tunnel full of corks yet?
		blo.s	.setWaterTarget				; if not, branch
		move.w	#$108,d1				; set water height to rise above the tunnel and lift the corks
		move.b	#2,(v_wtr_routine).w			; set to routine 2 (stop all further water changes)

	.setWaterTarget:
		move.w	d1,(v_waterpos3).w			; set target water height

	.return:
		rts						; return
        
; ===========================================================================
; ---------------------------------------------------------------------------
; Dynamic Water Heights - Labyrinth Zone Act 2
; ---------------------------------------------------------------------------

DynWater_LZ2:
		move.w	(v_screenposx).w,d0			; get current camera X-position

		move.w	#$328,d1				; keep water height near the top for the end of the water slide

		cmpi.w	#$500,d0				; has the screen passed the first wind tunnel?
		blo.s	.setWaterTarget				; if not, branch
		move.w	#$3C8,d1				; lower the water a bit for the large room of platforms

		cmpi.w	#$B00,d0				; has the screen reached the area just before the "double conveyor belts room"?
		blo.s	.setWaterTarget				; if not, branch
		move.w	#$428,d1				; lower the water more for the "double conveyor belts room", and the end of level signpost

	.setWaterTarget:
		move.w	d1,(v_waterpos3).w			; set target water height
		rts						; return

; ===========================================================================
; ---------------------------------------------------------------------------
; Dynamic Water Heights - Labyrinth Zone Act 3
; ---------------------------------------------------------------------------

DynWater_LZ3:
		move.w	(v_screenposx).w,d0			; get current camera X-position

		move.b	(v_wtr_routine).w,d2			; get current dynamic water routine
		bne.s	DynWater_LZ3_Routine1			; if not set to routine 0, branch

DynWater_LZ3_Routine0:
		move.w	#$900,d1				; force water to below $800 (this causes the water not to appear at all)

		cmpi.w	#$600,d0				; has the screen passed the area of the wall hole?
		blo.s	.setWaterTarget				; if not, branch
		cmpi.w	#$3C0,(v_player+obY).w			; is Sonic within the hole area between $3C0 and $5FF vertical?
		blo.s	.setWaterTarget				; ''
		cmpi.w	#$600,(v_player+obY).w			; ''
		bhs.s	.setWaterTarget				; if not, branch
		move.w	#$4C8,d1				; set new water height

		; TODO: the hole previously wrote $F8F9 to v_lvllayout+(layout_row*5)+12 to update the wall.
		; v_lvllayout no longer exists and the foreground is read from ROM, so this needs
		; a different approach (same as DLE_LZ3, see the TODO there).

		move.b	#1,(v_wtr_routine).w			; set to DynWater_LZ3_Routine1
		move.w	#sfx_Rumbling,d0			; set rumbling sound
		bsr.w	QueueSound2				; play it

	.setWaterTarget:
		move.w	d1,(v_waterpos3).w			; set target water height
		move.w	d1,(v_waterpos2).w			; change actual current water height instantly
		rts						; return
; ===========================================================================

DynWater_LZ3_Routine1:
		subq.b	#1,d2					; is dynamic water routine above 1?
		bne.s	DynWater_LZ3_Routine2			; if yes, branch

		move.w	#$4C8,d1				; set water height

		cmpi.w	#$770,d0				; has the screen reached the beginning of the "S" bendy tunnels to navigate through?
		blo.s	.setWaterTarget				; if not, branch
		move.w	#$308,d1				; raise water height to area with three spiked chains, and three spikes

		cmpi.w	#$1400,d0				; has the screen reached near the end of the level?
		blo.s	.setWaterTarget				; if not, branch
		cmpi.w	#$508,(v_waterpos3).w			; has the water destination been set for end of level yet (shallow for the lamppost)?
		beq.s	.checkEndArea				; if yes, branch
		cmpi.w	#$600,(v_player+obY).w			; is Sonic about to reach the end area (via underwater tunnel/bottom path)?
		bhs.s	.checkEndArea				; if yes, branch
		cmpi.w	#$280,(v_player+obY).w			; is Sonic about to reach the end area (via waterslide/top path)?
		bhs.s	.setWaterTarget				; if not, branch

	.checkEndArea:
		move.w	#$508,d1				; water height for ending area (shallow for the lamppost)
		move.w	d1,(v_waterpos2).w			; change actual current water height instantly

		cmpi.w	#$1770,d0				; has the screen reached the ending area with the lamppost, properly?
		blo.s	.setWaterTarget				; if not, branch
		move.b	#2,(v_wtr_routine).w			; set to DynWater_LZ3_Routine2

	.setWaterTarget:
		move.w	d1,(v_waterpos3).w			; set target water height
		rts						; return
; ===========================================================================

DynWater_LZ3_Routine2:
		subq.b	#1,d2					; is dynamic water routine above 2?
		bne.s	DynWater_LZ3_Routine3			; if yes, branch

		move.w	#$508,d1				; keep water height at shallow area for the lamppost

		cmpi.w	#$1860,d0				; has the screen reached the first cork on the floor?
		blo.s	.setWaterTarget				; if not, branch
		move.w	#$188,d1				; rise the water so the corks lift as platforms

		cmpi.w	#$1AF0,d0				; has the screen passed the area with a rest room?
		bhs.s	.advanceRoutine				; if yes, branch
		cmp.w	(v_waterpos2).w,d1			; has the water reached its target yet?
		bne.s	.setWaterTarget				; if not, branch (stay in routine 2 until it has)

	.advanceRoutine:
		move.b	#3,(v_wtr_routine).w			; set to DynWater_LZ3_Routine3 (wrap area)

	.setWaterTarget:
		move.w	d1,(v_waterpos3).w			; set target water height
		rts						; return
; ===========================================================================

DynWater_LZ3_Routine3:
		subq.b	#1,d2					; is dynamic water routine above 3?
		bne.s	DynWater_LZ3_Routine4			; if yes, branch

		move.w	#$188,d1				; keep water in place (just above rest room)

		cmpi.w	#$1AF0,d0				; has the screen passed the area with a rest room?
		blo.s	.setWaterTarget				; if not, branch
		move.w	#$900,d1				; force water to below $800 (this causes the water not to appear at all)

		cmpi.w	#$1BC0,d0				; has the screen reached the area with a shield?
		blo.s	.setWaterTarget				; if not, branch
		move.b	#4,(v_wtr_routine).w			; set to DynWater_LZ3_Routine4 (boss area)
		move.w	#$608,(v_waterpos3).w			; set water target
		move.w	#$7C0,(v_waterpos2).w			; force water height to start at (to speed up rising)
		move.b	#1,(f_switch+8).w			; set switch 8 (opens a hidden door/wall; a switch was probably removed during development)
		rts						; return
; ---------------------------------------------------------------------------

	.setWaterTarget:
		move.w	d1,(v_waterpos3).w			; set target water height
		move.w	d1,(v_waterpos2).w			; change actual current water height instantly
		rts						; return
; ===========================================================================

DynWater_LZ3_Routine4:
	if FixBugs
		; If Sonic is able to stay on the left side of the tunnel while going up,
		; it's possible to go through the boss battle without raising the water at all.
		cmpi.w	#$1DA0,d0				;  has the screen passed $1DA0 (left side of the tunnel)?
	else
		cmpi.w	#$1E00,d0				; has the screen passed $1E00 (right side of the tunnel)?
	endif
		blo.s	.return					; if not, branch
		move.w	#$128,(v_waterpos3).w			; set water destination to the top of the level, so the water rises slowly in the boss area

	.return:
		rts						; return

; ===========================================================================
; ---------------------------------------------------------------------------
; Dynamic Water Heights - Scrap Brain Zone Act 3 (Labyrinth Zone Act 4)
; ---------------------------------------------------------------------------

DynWater_SBZ3:
		move.w	#$228,d1				; keep water height high up
		cmpi.w	#$F00,(v_screenposx).w			; is the screen in the far right area of the level (longest path)?
		blo.s	.setWaterTarget				; if not, branch
		move.w	#$4C8,d1				; lower the water height

	.setWaterTarget:
		move.w	d1,(v_waterpos3).w			; set target water height
		rts						; return

; ===========================================================================
; ---------------------------------------------------------------------------
; Dynamic Water Heights - None
; ---------------------------------------------------------------------------

DynWater_None:
		rts

; End of function DynamicWater

    include	"_incObj/sub Waterslides.asm"
    include	"_incObj/sub Windtunnels.asm"