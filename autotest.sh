#!/bin/bash
#
#Usage: 

timeout 240 ~/.steam/steam/steamapps/common/RimWorld/RimWorldLinux quicktest

STATUS=$?
echo "Rimworld exited with status $STATUS"

BAD_ERROR='at RimWorld.ReadingPolicyDatabase.GenerateStartingPolicies'
LOG_FILE="$HOME/.config/unity3d/Ludeon Studios/RimWorld by Ludeon Studios/Player.log"

#Error base test
if grep "$BAD_ERROR" "$LOG_FILE"; then
	exit 1
else
	exit 0
fi

#Did the game hard crash or did it survive long enough to run the game?
if [[ "$STATUS" = 0 ]]; then
	exit 0
elif [[ "$STATUS" = 124 ]]; then
	#Rimworld ended by timeout
	exit 0
else
	exit 1
fi
