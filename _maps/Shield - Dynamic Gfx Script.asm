DPLC_adfc: mappingsTable
	mappingsTableEntry.w	DPLC_adfc_0
	mappingsTableEntry.w	DPLC_adfc_1
	mappingsTableEntry.w	DPLC_adfc_2
	mappingsTableEntry.w	DPLC_adfc_3
	mappingsTableEntry.w	DPLC_adfc_4
	mappingsTableEntry.w	DPLC_adfc_5

DPLC_adfc_0:	dplcHeader
 dplcEntry 4, 0
DPLC_adfc_0_End

DPLC_adfc_1:	dplcHeader
 dplcEntry 4, 4
DPLC_adfc_1_End

DPLC_adfc_2:	dplcHeader
 dplcEntry 4, 8
DPLC_adfc_2_End

DPLC_adfc_3:	dplcHeader
 dplcEntry 4, $C
DPLC_adfc_3_End

DPLC_adfc_4:	dplcHeader
 dplcEntry 4, $10
DPLC_adfc_4_End

DPLC_adfc_5:	dplcHeader
 dplcEntry $C, $14
DPLC_adfc_5_End

	even