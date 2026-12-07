; ===========================================================================
; >>> Decompression algorithms
	include	"_inc/Decompression/Enigma Decompression.asm"
	include	"_inc/Decompression/Kosinski Decompression.asm"
    include	"_inc/Decompression/KosinskiPlus Decompression.asm"

; ===========================================================================
; ---------------------------------------------------------------------------
; Subroutine to add all entries from a PLC list to the PLC queue
;
; Input:
;    d0 = index of PLC list
; ---------------------------------------------------------------------------

; Update this equate if you change the UNDERLYING compression format
; to something other than Kosinski (e.g. KosPlusDec for Kosinski+ Moduled).
PLC_Decompressor:	equ KosPlusDec

; ---------------------------------------------------------------------------

AddPLC_Direct:	; a1 = already points to the start of a PLC list (skip PLC ID system)
		movem.l	a1-a2,-(sp)				; store register data
		bra.s	AddPLC_ListSet				; PLC list was already set in a1
; ---------------------------------------------------------------------------

NewPLC:		; like AddPLC, but clear the PLC queue first
		bsr.s	ClearPLC				; clear previous PLC list
; ---------------------------------------------------------------------------

AddPLC:		; load a PLC list via the regular PLC ID system
		movem.l	a1-a2,-(sp)				; store register data
		lea	(ArtLoadCues).l,a1			; load PLC list address
		add.w	d0,d0					; double for word-based indexing
		move.w	(a1,d0.w),d0				; load correct relative add address
		lea	(a1,d0.w),a1				; add and load actual address of list

AddPLC_ListSet:
		move.w	(a1)+,d0				; load size of list
		bmi.s	.return					; if there is no list, branch

		lea	(v_plc_buffer).w,a2			; load PLC process list
	.findspace:
		tst.l	(a2)					; is this slot taken?
		beq.s	.fillQueue				; if not, branch
		addq.w	#plc_slot_size,a2			; advance to next slot
		bra.s	.findspace				; recheck

.fillQueue:
		cmpa.l	#v_plc_buffer_only_end,a2		; is PLC queue full?
		bhs.s	.overflow				; if yes, overflow...
		move.l	(a1)+,(a2)+				; copy Nemesis art address
		move.w	(a1)+,(a2)+				; copy VRAM location to dump to
		dbf	d0,.fillQueue				; repeat for all entries

	.return:
		movem.l	(sp)+,a1-a2				; restore register data
		rts						; return
; ---------------------------------------------------------------------------

.overflow:
	ifdef RaiseError
		RaiseError "PLC queue overflow"			; show a proper error message if vladikcomper's debugger is installed
	else
		; WARNING: This will just silently drop the new PLC request and move on like nothing happened!
		bra.s	.return					; otherwise, just silently return...
	endif
; End of function AddPLC

; ===========================================================================
; ---------------------------------------------------------------------------
; Subroutine to clear the PLC queue and all helper variables
; ---------------------------------------------------------------------------

ClearPLC:
		lea	(v_plc_buffer).w,a2			; load PLC process list
		moveq	#(v_plc_buffer_end-v_plc_buffer)/4-1,d1	; set size of list
	.loop:	clr.l	(a2)+					; clear PLC process list
		dbf	d1,.loop				; repeat until entire list is cleared
		rts						; return
; End of function ClearPLC

; ===========================================================================
; ---------------------------------------------------------------------------
; Subroutine to directly load a full PLC list, blocking until done.
; ---------------------------------------------------------------------------
; Input:
;    d0 = index of PLC list
; ---------------------------------------------------------------------------

QuickPLC:
		bsr.w	NewPLC					; write PLC ID to new queue on the fly...
; ---------------------------------------------------------------------------

.loop:
		move.b	#id_VBlank_PaletteFade,(v_vblank_routine).w ; set VBlank routine (palette fade is good enough)
		bsr.w	WaitForVBlank				; execute PLC and DMA in VBlank
		tst.l	(v_plc_buffer).w			; is more work to be done?
		bne.s	.loop					; if yes, loop
		tst.b	(v_plc_Busy).w				; has last entry failed to get DMA'd in time?
		bne.s	.loop					; if yes, VBlank for one extra frame
		rts						; return
; End of function QuickPLC


; ===========================================================================
; ---------------------------------------------------------------------------
; Subroutine to execute PLC (decompress queued entries and queue for DMA)
; ---------------------------------------------------------------------------

ExecutePLC:
		tst.l	(v_plc_buffer).w			; does PLC queue contain any work for us?
		beq.s	.queueEmpty				; if not, branch

		movem.l	d0-a6,-(sp)				; backup all registers
		move.w	#Art_Buffer,(v_plc_BufferPtr).w		; reset decompression buffer pointer to start
		bsr.s	.executePLC				; execute the next PLC entry
		movem.l	(sp)+,d0-a6				; restore backed-up registers

	.queueEmpty:
		rts						; nothing to do
; ---------------------------------------------------------------------------

.executePLC:
		tst.b	(v_plc_Modules).w			; is multi-module decompression currently in progress?
		bne.s	.decompressAndQueueDMA			; if yes, continue decompressing next module
		; fresh entry...

; ---------------------------------------------------------------------------
; Process PLC queue (get next entry, prepare variables, get module count...)
; ---------------------------------------------------------------------------

.getNewPLCEntry:
		lea	(v_plc_buffer).w,a0			; get next entry of PLC queue
		move.l	(a0)+,d0				; get art offset
		move.w	(a0)+,(v_plc_VRAMAddr).w		; remember start VRAM address
		movea.l	d0,a0					; get art pointer

		move.w	(a0)+,d2				; get moduled header
		move.l	a0,(v_plc_ArtPtr).w			; remember start address of compressed data
		move.w	d2,d3					; copy module header
		and.w	#$F000,d2				; high nybble contains number of total modules - 1
		rol.w	#4,d2					; move to low nybble
		and.w	#$0FFF,d3				; get size of the last module
		seq.b	d3					; d3 = 0 if last module size is non-zero, -1 otherwise
		add.b	d3,d2					; reduce number of modules if the last module's size is zero

		addq.b	#1,d2					; make module count 1-based
		move.b	d2,(v_plc_Modules).w			; get number of modules to decompress
		; begin decompressing first module...

; ---------------------------------------------------------------------------
; Decompress a single module and queue it for DMA
; ---------------------------------------------------------------------------

.decompressAndQueueDMA:
		movea.w	(v_plc_BufferPtr).w,a1			; a1 = decompression buffer
		move.l	(v_plc_ArtPtr).w,a0			; a0 = compressed art pointer

		bsr.w	PLC_Decompressor			; decompress module to buffer using the specified decompressor

	if PLC_Decompressor=KosDec ; <== DO NOT CHANGE! This special case is ONLY relevant for regular KosDec, it must NOT be used with KosPlusDec or any other format!
		; Regular Kosinski-Moduled compression has a unique quirk not found in any other moduled compression:
		; "[...] all modules but the last are padded out to a size which is a multiple of $10 bytes."
		; Because of this, we need to manually adjust the compressed art pointer to account for it.
		move.l	(v_plc_ArtPtr).w,d0			; get base compressed art offset before decompression began
		sub.l	a0,d0					; subtract by actual end of pointer after compression
		andi.l	#$F,d0					; default limit is a maximum of 16 KosM padding bytes
		adda.l	d0,a0					; adjust final art pointer to account for KosM padding
	endif
		move.l	a0,(v_plc_ArtPtr).w			; remember compressed art pointer

		movea.w	(v_plc_BufferPtr).w,a0			; a0 = source
		move.w	a1,d3					; d3 = end of buffer
		sub.w	a0,d3					; d3 = size of decompressed module
		add.w	d3,(v_plc_BufferPtr).w			; adjust decompression buffer pointer
		move.l	a0,d1					; d1 = source address
		andi.l	#$FFFFFF,d1				; mask to 24-bit address
		move.w	(v_plc_VRAMAddr).w,d2			; d2 = destination VRAM address
		add.w	d3,(v_plc_VRAMAddr).w			; adjust destination VRAM address
		lsr.w	#1,d3					; d3 = DMA transfer length (transfer size / 2)

		move.w	sr,-(sp)				; remember interrupt state
		disable_ints					; need to disable interrupts while accessing DMA queue
		jsr	(QueueDMATransfer).l			; queue decompressed art to be DMA'd
		move.w	(sp)+,sr				; restore previous interrupt state

		subq.b	#1,(v_plc_Modules).w			; decrement number of remaining modules
		bne.s	.return					; if this is a multi-module asset and more modules are left to do, branch
		; all modules for this entry are completed, go to next PLC entry...

; ---------------------------------------------------------------------------
; When a single PLC entry (with all modules) has been fully decompressed
; ---------------------------------------------------------------------------

.entryCompleted:
		; Shift the whole PLC queue 6 bytes to the left
		lea	(v_plc_buffer).w,a0			; load PLC process list
		moveq	#(v_plc_buffer_only_end-v_plc_buffer-plc_slot_size)/4-1,d0 ; set size of list
	.loop:	move.l	plc_slot_size(a0),(a0)+			; shift contents of PLC buffer up 6 bytes
		dbf	d0,.loop				; repeat until done

		; Properly 'POP' last entry
		if (v_plc_buffer_only_end-v_plc_buffer-plc_slot_size)&2
			move.w	plc_slot_size(a0),(a0)		; pop trailing word of last entry
		endif
		clr.l	(v_plc_buffer_only_end-plc_slot_size+0).w ; clear art location of last entry
		clr.w	(v_plc_buffer_only_end-plc_slot_size+4).w ; clear VRAM dump location of last entry

		; Immediately execute the next PLC entry if it's small enough to fit into the buffer
		tst.l	(v_plc_buffer).w			; are more tasks in the PLC queue?
		beq.s	.return					; if not, branch
		movea.l	(v_plc_buffer).w,a0			; get art location of next entry from PLC queue
		move.w	(a0),d0					; get module header of art data
		move.w	#Art_Buffer_End,d1			; get end location of decompression buffer
		sub.w	(v_plc_BufferPtr).w,d1			; d1 = remaining space in buffer
		cmp.w	d1,d0					; is remaining space in buffer big enough for the next entry?
		bge.s	.return					; if not, branch
		movea.w	(VDP_Command_Buffer_Slot).w,a0		; get current DMA queue length
		cmpa.w	#VDP_Command_Buffer_Slot,a0		; is DMA queue already full?
		bne.w	.getNewPLCEntry				; if not, immediately execute next PLC entry

.return:
		rts						; return
; End of function ExecutePLC

; ---------------------------------------------------------------------------
; ===========================================================================
