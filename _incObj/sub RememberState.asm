; ===========================================================================
; ---------------------------------------------------------------------------
; Subroutine to check if an object has gone off screen:
; - If it hasn't, queue the sprite for display.
; - If it has, try to find the relevant entry in the respawn table to clear
;   the respawn block flag (i.e. remember its state), and delete the object.
; ---------------------------------------------------------------------------

RememberState:
		out_of_range	DeleteObject			; if off-screen, clear the respawn flag and delete the object
		bra.w	DisplaySprite				; object is on-screen, display sprite
; End of function RememberState