; ===========================================================================
; ---------------------------------------------------------------------------
; Object 3E - Prison capsule after boss fights
; ---------------------------------------------------------------------------

Prison:
        moveq   #0,d0
        move.b  obRoutine(a0),d0
        move.w  Pri_Index(pc,d0.w),d1
        jsr     Pri_Index(pc,d1.w)

        out_of_range	jmp .delete
        jmp     (DisplaySprite).l
.delete:
        DeleteObject
        rts
; ===========================================================================

Pri_Index:
        dc.w Pri_Main-Pri_Index          ; 0
        dc.w Pri_BodyMain-Pri_Index      ; 2
        dc.w Pri_Switch-Pri_Index        ; 4
        dc.w Pri_Invalid-Pri_Index       ; 6 (unused; reserved slot)
        dc.w Pri_Invalid-Pri_Index       ; 8 (unused; reserved slot)
        dc.w Pri_Explosion-Pri_Index     ; A
        dc.w Pri_Animals-Pri_Index       ; C
        dc.w Pri_EndAct-Pri_Index        ; E

pri_origY:      equ objoff_30
; ===========================================================================

Pri_Var:        ; routine, width, priority, frame
        dc.b 2, 64/2, 4, 0              ; subtype 0 - capsule
        dc.b 4, 24/2, 5, 1              ; subtype 1 - switch
; ===========================================================================

Pri_Invalid:
        rts
; ===========================================================================

Pri_Main:       ; Routine 0
        move.l  #Map_Pri,obMap(a0)
        move.w  #ArtTile_Prison_Capsule,obGfx(a0)
        move.b  #sprite_cam_field,obRender(a0)
        move.w  obY(a0),pri_origY(a0)

        moveq   #0,d0
        move.b  obSubtype(a0),d0
        cmpi.w  #1,d0                   ; only subtypes 0 and 1 remain
        bls.s   .validSubtype
        clr.b   obSubtype(a0)           ; invalid subtype defaults to capsule
        moveq   #0,d0

    .validSubtype:
        lsl.w   #2,d0                   ; 4 bytes per entry
        lea     Pri_Var(pc,d0.w),a1
        move.b  (a1)+,obRoutine(a0)
        move.b  (a1)+,obActWid(a0)
        moveq   #0,d1
        move.b  (a1)+,d1
        lsl.w   #7,d1
        move.w  d1,obPriority(a0)
        move.b  (a1)+,obFrame(a0)
        rts
; ===========================================================================

Pri_BodyMain:   ; Routine 2
        cmpi.b  #2,(v_bossstatus).w
        beq.s   .openCapsule

        move.w  #64/2+sonic_solid_width,d1
        move.w  #48/2,d2
        move.w  #48/2,d3
        move.w  obX(a0),d4
        jmp     (SolidObject).l

    .openCapsule:
        tst.b   obSolid(a0)
        beq.s   .showOpened
        clr.b   obSolid(a0)
        bclr    #3,(v_player+obStatus).w
        bset    #1,(v_player+obStatus).w

    .showOpened:
        move.b  #2,obFrame(a0)
        rts
; ===========================================================================

Pri_Switch:     ; Routine 4
        move.w  #24/2+sonic_solid_width,d1
        move.w  #16/2,d2
        move.w  #16/2,d3
        move.w  obX(a0),d4
        jsr     (SolidObject).l
        lea     (Ani_Pri).l,a1
        jsr     (AnimateSprite).l
        move.w  pri_origY(a0),obY(a0)

        tst.b   obSolid(a0)
        beq.s   .return
        addq.w  #8,obY(a0)
        move.b  #$A,obRoutine(a0)
        move.w  #1*60,obTimeFrame(a0)
        clr.b   (f_timecount).w
        clr.b   (f_lockscreen).w
        clr.b   obSolid(a0)
        bclr    #3,(v_player+obStatus).w
        bset    #1,(v_player+obStatus).w

    .return:
        rts
; ===========================================================================

Pri_Explosion:  ; Routine $A
        moveq   #7,d0
        and.b   (v_vblank_byte).w,d0
        bne.s   .chkSpawnAnimals

        jsr     (FindFreeObj).l
        bne.s   .chkSpawnAnimals
        _move.b #id_Explosion,obID(a1)
        move.w  obX(a0),obX(a1)
        move.w  obY(a0),obY(a1)
        jsr     (RandomNumber).l
        moveq   #0,d1
        move.b  d0,d1
        lsr.b   #2,d1
        subi.w  #32,d1
        add.w   d1,obX(a1)
        lsr.w   #8,d0
        lsr.b   #3,d0
        add.w   d0,obY(a1)

    .chkSpawnAnimals:
        subq.w  #1,obTimeFrame(a0)
        beq.s   Pri_SpawnAnimals
        rts
; ---------------------------------------------------------------------------

Pri_SpawnAnimals:
        move.b  #2,(v_bossstatus).w
        move.b  #$C,obRoutine(a0)
        move.b  #4,obFrame(a0)
        move.w  #(2*60)+30,obTimeFrame(a0)
        addi.w  #32,obY(a0)

        moveq   #8-1,d6
        move.w  #(2*60)+34,d5
        moveq   #-28,d4
    .loop:
        jsr     (FindFreeObj).l
        bne.s   .return
        _move.b #id_Animals,obID(a1)
        move.w  obX(a0),obX(a1)
        move.w  obY(a0),obY(a1)
        add.w   d4,obX(a1)
        addq.w  #7,d4
        move.w  d5,animal_prisondelay(a1)
        subq.w  #8,d5
        dbf     d6,.loop

    .return:
        rts
; ===========================================================================

Pri_Animals:    ; Routine $C
        moveq   #7,d0
        and.b   (v_vblank_byte).w,d0
        bne.s   .chkDelay

        jsr     (FindFreeObj).l
        bne.s   .chkDelay
        _move.b #id_Animals,obID(a1)
        move.w  obX(a0),obX(a1)
        move.w  obY(a0),obY(a1)
        jsr     (RandomNumber).l
        andi.w  #$1F,d0
        subq.w  #6,d0
        tst.w   d1
        bpl.s   .setX
        neg.w   d0
    .setX:
        add.w   d0,obX(a1)
        move.w  #12,animal_prisondelay(a1)

    .chkDelay:
        subq.w  #1,obTimeFrame(a0)
        bne.s   .return
        addq.b  #2,obRoutine(a0)
    if FixBugs=0
        move.w  #3*60,obTimeFrame(a0)
    endif

    .return:
        rts
; ===========================================================================

Pri_EndAct:     ; Routine $E
    if FixBugs
        moveq   #(v_lvlobjend-v_lvlobjspace)/object_size-1,d0
        moveq   #id_Animals,d1
        moveq   #object_size,d2
        lea     (v_lvlobjspace).w,a1
    else
        moveq   #(v_objspace_end-(v_objspace+object_size*1))/object_size/2-1,d0
        moveq   #id_Animals,d1
        moveq   #object_size,d2
        lea     (v_objspace+object_size*1).w,a1
    endif

.loopFindAnimals:
        cmp.b   obID(a1),d1
        beq.s   .return
        adda.w  d2,a1
        dbf     d0,.loopFindAnimals

		move.b	#1,(f_lockctrl).w	; lock controls
		clr.w	(v_jpadhold2).w		; clear inputs before locking controls

		lea	(v_player).w,a1		; load Sonic object to a1
		tst.b	obID(a1)		; has Sonic been deleted (because he entered the giant ring)?
		beq.s	.bigRing		; if yes, branch
		btst	#1,obStatus(a1)		; is Sonic still in the air?
		bne.w	.return			; if yes, wait until he has landed

		moveq	#0,d0			; set d0 to 0
		move.w	d0,obInertia(a1)	; clear Sonic's ground inertia
		move.w	d0,obVelX(a1)		; clear Sonic's X-velocity
		move.b	#1,victorypose(a1)	; set Sonic's victory pose flag

.bigRing:
        jsr     (GotThroughAct).l
    if FixBugs
        addq.l  #4,sp
    endif
        DeleteObject
        rts

    .return:
        rts
; ===========================================================================

        include "_anim/Prison Capsule.asm"
Map_Pri:    include "_maps/Prison Capsule.asm"
