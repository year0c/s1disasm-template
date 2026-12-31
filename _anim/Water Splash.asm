; ---------------------------------------------------------------------------
; Animation script - water splash
; ---------------------------------------------------------------------------

Ani_Splash2: dc.w .splash-Ani_Splash2

.splash:	dc.b 1
		dc.b 0, 1, 2, 3, 4, 5, 6, 7, 8
		dc.b afRoutine
		even
