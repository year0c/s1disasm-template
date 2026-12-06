Map_e2d9: mappingsTable
	mappingsTableEntry.w	Map_Pri_internal_capsule
	mappingsTableEntry.w	Map_Pri_internal_switch1
	mappingsTableEntry.w	Map_Pri_internal_broken
	mappingsTableEntry.w	Map_Pri_internal_switch2
    mappingsTableEntry.w    Map_Pri_internal_empty

Map_Pri_internal_capsule:	spriteHeader
 spritePiece -$10, -$20, 4, 1, 0, 0, 0, 1, 0
 spritePiece -$20, -$18, 4, 2, 4, 0, 0, 1, 0
 spritePiece 0, -$18, 4, 2, $C, 0, 0, 1, 0
 spritePiece -$20, -8, 4, 3, $14, 0, 0, 1, 0
 spritePiece 0, -8, 4, 3, $20, 0, 0, 1, 0
 spritePiece -$20, $10, 4, 2, $2C, 0, 0, 1, 0
 spritePiece 0, $10, 4, 2, $34, 0, 0, 1, 0
Map_Pri_internal_capsule_End

Map_Pri_internal_switch1:	spriteHeader
 spritePiece -$C, -8, 3, 2, $3C, 0, 0, 1, 0
Map_Pri_internal_switch1_End

Map_Pri_internal_broken:	spriteHeader
 spritePiece -$20, 0, 3, 1, $42, 0, 0, 1, 0
 spritePiece -$20, 8, 4, 1, $45, 0, 0, 1, 0
 spritePiece $10, 0, 2, 1, $49, 0, 0, 1, 0
 spritePiece 0, 8, 4, 1, $4B, 0, 0, 1, 0
 spritePiece -$20, $10, 4, 2, $2C, 0, 0, 1, 0
 spritePiece 0, $10, 4, 2, $34, 0, 0, 1, 0
Map_Pri_internal_broken_End

Map_Pri_internal_switch2:	spriteHeader
 spritePiece -$C, -8, 3, 2, $4F, 0, 0, 1, 0
Map_Pri_internal_switch2_End

Map_Pri_internal_empty: spriteHeader
Map_Pri_internal_empty_End

	even