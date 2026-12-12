; ===========================================================================
; ---------------------------------------------------------------------------
; Object 1B - Speed booster
; ---------------------------------------------------------------------------

SpeedBooster:
        moveq   #0,d0
        move.b  obRoutine(a0),d0
        move.w  SpeedBooster_Index(pc,d0.w),d1
        jsr     SpeedBooster_Index(pc,d1.w)

        out_of_range.s  .delete
        jmp     (DisplaySprite).l
.delete:
        jmp     (DeleteObject).l
; ===========================================================================

SpeedBooster_Index:
        dc.w    SpeedBooster_Init-SpeedBooster_Index    ; 0
        dc.w    SpeedBooster_Main-SpeedBooster_Index    ; 2

speedbooster_boostspeed = objoff_30

SpeedBooster_BoostSpeeds:
        dc.w    $1000
        dc.w    $0A00
; ===========================================================================

SpeedBooster_Init:      ; Routine 0
        addq.b  #2,obRoutine(a0)        ; advance to SpeedBooster_Main
        move.l  #Map_SpeedBooster,obMap(a0)
        move.w  #ArtTile_SpeedBooster,obGfx(a0)
        move.b  #sprite_cam_field,obRender(a0)
        move.b  #64/2,obActWid(a0)
        move.w  #priority4,obPriority(a0)

        moveq   #0,d0
        move.b  obSubtype(a0),d0
        andi.w  #2,d0
        move.w  SpeedBooster_BoostSpeeds(pc,d0.w),speedbooster_boostspeed(a0)
        move.b  #0,obAnim(a0)
        rts
; ===========================================================================

SpeedBooster_Main:      ; Routine 2
        lea     (Ani_SpeedBooster).l,a1
        jsr     (AnimateSprite).l

        ; Build unsigned, longword bounds from the word-sized object coordinates.
        moveq   #0,d0
        move.w  obX(a0),d0
        move.l  d0,d1
        subi.l  #$10,d0                ; left bound
        addi.l  #$10,d1                ; right bound

        moveq   #0,d2
        move.w  obY(a0),d2
        move.l  d2,d3
        subi.l  #$10,d2                ; top bound
        addi.l  #$10,d3                ; bottom bound

        lea     (v_player).w,a1

        btst    #status_in_air_bit,obStatus(a1)
        bne.s   .return

        moveq   #0,d4
        move.w  obX(a1),d4
        cmp.l   d0,d4
        blo.s   .return
        cmp.l   d1,d4
        bhs.s   .return

        moveq   #0,d4
        move.w  obY(a1),d4
        cmp.l   d2,d4
        blo.s   .return
        cmp.l   d3,d4
        bhs.s   .return

        bsr.w   SpeedBooster_GiveBoost

.return:
        rts
; ===========================================================================

SpeedBooster_GiveBoost:
        move.w  obVelX(a1),d0
        btst    #status_xflip_bit,obStatus(a0)    ; booster facing left?
        beq.s   .checkSpeed
        neg.w   d0

.checkSpeed:
        cmpi.w  #$1000,d0
        bge.s   .playSound

        move.w  speedbooster_boostspeed(a0),obVelX(a1)
        bclr    #status_xflip_bit,obStatus(a1)    ; face right
        btst    #status_xflip_bit,obStatus(a0)
        beq.s   .setInertia
        bset    #status_xflip_bit,obStatus(a1)    ; face left
        neg.w   obVelX(a1)

.setInertia:
        move.w  #$F,locktime(a1)                  ; briefly prevent turning
        move.w  obVelX(a1),obInertia(a1)
        bclr    #status_pushing_bit,obStatus(a1)

.playSound:
        move.w  #sfx_Spring,d0
        jsr     (QueueSound2).l
        rts
; ===========================================================================

KosPM_SpeedBooster: binclude "artkospm/SpeedBooster.kospm"
        even
        include "_anim/SpeedBooster.asm"
Map_SpeedBooster:   include "_maps/SpeedBooster.asm"
