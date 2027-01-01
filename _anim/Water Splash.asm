; ---------------------------------------------------------------------------
; Animation script - water splash
; ---------------------------------------------------------------------------

Ani_Splash2: dc.w .splash-Ani_Splash2

.splash:	dc.b 4
		dc.b 0, 1, 2
		dc.b afRoutine
		even
