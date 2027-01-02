; ===========================================================================
; ---------------------------------------------------------------------------
; Wind tunnels subroutine (zone-agnostic, data-driven)
; ---------------------------------------------------------------------------

WindTunnels:
		tst.w	(v_debuguse).w				; is debug mode being used?
		bne.w	.return					; if yes, ignore wind tunnels

		; --- look up this zone and act's wind tunnel record ---
		moveq	#0,d0
		move.b	(v_zone).w,d0				; current zone ID
		lsl.w	#2,d0					; longword index
		lea	(WindTunnel_ZonePtrs).l,a2
		movea.l	(a2,d0.w),a2				; zone's act table (or 0)
		cmpa.l	#0,a2					; does this zone have wind tunnels?
		beq.w	.return					; if not, return

		moveq	#0,d0
		move.b	(v_act).w,d0				; current act number
		lsl.w	#2,d0					; longword index
		movea.l	(a2,d0.w),a2				; act's wind tunnel record (or 0)
		cmpa.l	#0,a2					; does this act have wind tunnels?
		beq.w	.return					; if not, return

		move.w	(a2)+,d3				; suction direction (0 = down, 1 = up)
		move.w	(a2)+,d1				; number of tunnel sets
		beq.w	.return					; empty record, return
		subq.w	#1,d1					; convert to dbf counter

		lea	(v_player).w,a1				; load Sonic player object

.loopWindTunnelSets:
		move.w	obX(a1),d0				; get Sonic's current X-position
		cmp.w	(a2),d0					; compare with left boundary of wind tunnel
		blo.w	.notInTunnel				; branch if Sonic is left of wind tunnel
		cmp.w	4(a2),d0				; compare with right boundary of wind tunnel
		bhs.w	.notInTunnel				; branch if Sonic is right of wind tunnel

		move.w	obY(a1),d2				; get Sonic's current Y-position
	if FixBugs
		; Needed to fix an out-of-range error for the below bugfix.
		cmp.w	2(a2),d2				; compare with top boundary of wind tunnel
		blo.w	.notInTunnel				; branch if Sonic is above wind tunnel
		cmp.w	6(a2),d2				; compare with bottom boundary of wind tunnel
		bhs.w	.notInTunnel				; branch if Sonic is below wind tunnel
	else
		cmp.w	2(a2),d2				; compare with top boundary of wind tunnel
		blo.s	.notInTunnel				; branch if Sonic is above wind tunnel
		cmp.w	6(a2),d2				; compare with bottom boundary of wind tunnel
		bhs.s	.notInTunnel				; branch if Sonic is below wind tunnel
	endif

		move.b	(v_vblank_byte).w,d0			; get current VBlank counter
		andi.b	#$3F,d0					; only play water sound every $40 frames
		bne.s	.skipSound				; branch on other frames
		move.w	#sfx_Waterfall,d0			; play water rushing sound
		jsr	(QueueSound2).l				; (same one that is used by GHZ waterfalls)
	.skipSound:

		tst.b	(f_wtunneldisallow).w			; are wind tunnels disabled?
		bne.w	.return					; if yes, branch
		cmpi.b	#4,obRoutine(a1)			; is Sonic hurt/dying?
		bhs.s	.disableTunnel				; if yes, branch
		move.b	#1,(f_wtunnelmode).w			; set flag that Sonic is in a wind tunnel

	if FixBugs
		; d0 was overwritten earlier but here it's used as if it wasn't!
		move.w	obX(a1),d0				; get Sonic's current X-position again
	endif
		subi.w	#128,d0					; move trigger zone for left side 128px further to the left
		cmp.w	(a2),d0					; is Sonic within 128px before the left side of the tunnel? ("suction")
		bhs.s	.moveSonic				; if not, branch

		moveq	#2,d0					; move Sonic 2px/frame
		tst.w	d3					; does this tunnel suck upward?
		beq.s	.suck					; if not, branch
		neg.w	d0					; move Sonic up instead
	.suck:	add.w	d0,obY(a1)				; adjust Sonic's Y-axis 2px/frame before tunnel

	.moveSonic:
		addq.w	#4,obX(a1)				; move Sonic 4px/frame to the right
		move.w	#$400,obVelX(a1)			; set Sonic's X-speed to the right
		move.w	#0,obVelY(a1)				; clear vertical movement
		move.b	#id_Float2,obAnim(a1)			; use floating animation
		bset	#status_in_air_bit,obStatus(a1)		; set Sonic's in-air flag

	.chkUp:
		btst	#bitUp,(v_jpadhold2).w			; is up button being held?
		beq.s	.chkDown				; if not, branch
	if FixBugs
		; Knuckles in Sonic 2 prevents players from going above wind-tunnels.
		move.w	obY(a1),d2				; get Sonic's Y-position
		cmp.w	2(a2),d2				; is Sonic about to go above the wind tunnel?
		bls.s	.chkDown				; if yes, branch
	endif
		subq.w	#1,obY(a1)				; move Sonic up in tunnel

	.chkDown:
		btst	#bitDn,(v_jpadhold2).w			; is down button being held?
		beq.s	.return2				; if not, branch
		addq.w	#1,obY(a1)				; move Sonic down in tunnel

	.return2:
		rts						; return
; ===========================================================================

.notInTunnel:
		addq.w	#8,a2					; advance to next set of boundaries
		dbf	d1,.loopWindTunnelSets			; repeat for each remaining set in this act

		tst.b	(f_wtunnelmode).w			; was the tunnel active and flowing originally?
		beq.s	.return					; if not, branch
		move.b	#id_Walk,obAnim(a1)			; use walking animation on tunnel exit

	.disableTunnel:
		clr.b	(f_wtunnelmode).w			; clear flag that Sonic is in a wind tunnel

	.return:
		rts						; return
; End of function WindTunnels

; ===========================================================================
; ---------------------------------------------------------------------------
; Wind tunnel data: per-zone pointers, then per-act records
; ---------------------------------------------------------------------------
WindTunnel_ZonePtrs:
		dc.l	0					; zone 0: GHZ (no wind tunnels)
		dc.l	WindTunnel_LZActs			; zone 1: LZ
		dc.l	0					; zone 2: MZ
		dc.l	0					; zone 3: SLZ
		dc.l	0					; zone 4: SYZ
		dc.l	0					; zone 5: SBZ
		dc.l	0					; Ending
		dc.l	0					; Title
	if (*-WindTunnel_ZonePtrs)<>(8*4)
		error "WindTunnel_ZonePtrs must have one entry per zone"
	endif

WindTunnel_LZActs:
		dc.l	WindTunnel_LZ1				; act 0: LZ act 1
		dc.l	WindTunnel_LZ2				; act 1: LZ act 2
		dc.l	WindTunnel_LZ3				; act 2: LZ act 3
		dc.l	WindTunnel_SBZ3				; act 3: SBZ act 3 (LZ act 4)

; Record format:
;   dc.w suction direction (0 = down, 1 = up)
;   dc.w number of tunnel sets
;   per set: dc.w left, top, right, bottom boundaries
WindTunnel_LZ1:
		dc.w	0, 2
		dc.w	$A80, $300, $C10, $380		; 1st set
		dc.w	$F80, $100, $1410, $180		; 2nd set

WindTunnel_LZ2:
		dc.w	1, 1
		dc.w	$460, $400, $710, $480

WindTunnel_LZ3:
		dc.w	0, 1
		dc.w	$A20, $600, $1610, $6E0

WindTunnel_SBZ3:
		dc.w	0, 1
		dc.w	$C80, $600, $13D0, $680
		even
; ===========================================================================
