; ---------------------------------------------------------------------------
; Animation script - monitors
; ---------------------------------------------------------------------------

Ani_Monitor:	dc.w .eggman-Ani_Monitor
		dc.w .sonic-Ani_Monitor
		dc.w .shoes-Ani_Monitor
		dc.w .shield-Ani_Monitor
		dc.w .invincible-Ani_Monitor
		dc.w .rings-Ani_Monitor
		dc.w .s-Ani_Monitor
		dc.w .goggles-Ani_Monitor
		dc.w .breaking-Ani_Monitor

.eggman:	dc.b 1
		dc.b 0, 2, 2, 1, 2, 2, 0, 2, 2
		dc.b afEnd
		even

.sonic:		dc.b 1
		dc.b 0, 3, 3, 1, 3, 3, 0, 3, 3
		dc.b afEnd
		even

.shoes:		dc.b 1
		dc.b 0, 4, 4, 1, 4, 4, 0, 4, 4
		dc.b afEnd
		even

.shield:	dc.b 1
		dc.b 0, 5, 5, 1, 5, 5, 0, 5, 5
		dc.b afEnd
		even

.invincible:	dc.b 1
		dc.b 0, 6, 6, 1, 6, 6, 0, 6, 6
		dc.b afEnd
		even

.rings:		dc.b 1
		dc.b 0, 7, 7, 1, 7, 7, 0, 7, 7
		dc.b afEnd
		even

.s:		dc.b 1
		dc.b 0, 8, 8, 1, 8, 8, 0, 8, 8
		dc.b afEnd
		even

.goggles:	dc.b 1
		dc.b 0, 9, 9, 1, 9, 9, 0, 9, 9
		dc.b afEnd
		even

.breaking:	dc.b 2
		dc.b 0, 1, 0
		dc.b $A
		dc.b afBack, 1
		even
