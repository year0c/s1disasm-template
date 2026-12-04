; ---------------------------------------------------------------------------
; Animation script - invincibility stars
; ---------------------------------------------------------------------------

Ani_InvincibilityStars:
		dc.w .stars1-Ani_InvincibilityStars
		dc.w .stars2-Ani_InvincibilityStars
		dc.w .stars3-Ani_InvincibilityStars
		dc.w .stars4-Ani_InvincibilityStars

.stars1:	dc.b 5
		dc.b 1, 2, 3, 4
		dc.b afEnd
		even

.stars2:	dc.b 0
		dc.b 1, 1, 0, 1, 1, 0, 2, 2, 0, 2, 2, 0
		dc.b 3, 3, 0, 3, 3, 0, 4, 4, 0, 4, 4, 0
		dc.b afEnd
		even

.stars3:	dc.b 0
		dc.b 1, 1, 0, 1, 0, 0, 2, 2, 0, 2, 0, 0
		dc.b 3, 3, 0, 3, 0, 0, 4, 4, 0, 4, 0, 0
		dc.b afEnd
		even

.stars4:	dc.b 0
		dc.b 1, 0, 0, 1, 0, 0, 2, 0, 0, 2, 0, 0
		dc.b 3, 0, 0, 3, 0, 0, 4, 0, 0, 4, 0, 0
		dc.b afEnd
		even
