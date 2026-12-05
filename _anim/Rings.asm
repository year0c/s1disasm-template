; ---------------------------------------------------------------------------
; Animation script - ring sparkle (rings themselves are animated with Sync2)
; ---------------------------------------------------------------------------

Ani_Ring:	dc.w .ring-Ani_Ring

.ring:		dc.b 5, 1, 2, 3, 4, afRoutine
    even
