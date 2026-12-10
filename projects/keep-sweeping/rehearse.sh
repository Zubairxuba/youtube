#!/bin/bash
# rehearsal pass with stills, only when the Mac has been idle 150 s (it brings Studio forward). Studio must be in Play, fresh.
cd "$(dirname "$0")"; rm -f ../../roblox/go.txt; mkdir -p qa/stills
./wait_idle.sh "${IDLE:-150}" || { echo "NO IDLE WINDOW"; exit 1; }
caffeinate -u -t 5; ./show_studio.sh; sleep 4
wid=$(swift ../../studio/bin/winid.swift); [[ "$wid" =~ ^[1-9][0-9]*$ ]] || { echo "Studio window not on screen"; exit 1; }
caffeinate -du -t 240 &
rm -f qa/camlog.txt
../../studio/venv/bin/python stills.py "$wid" ${1:+"$1"}; rc=$?
sleep 12; rm -f ../../roblox/go.txt; exit $rc
