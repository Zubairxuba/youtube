#!/bin/bash
# music version: score ducked under the voice (2026-11-25: -10 dB + 4:1 ducking left it 32 dB under the voice, inaudible; this sits ~13 dB under)
ffmpeg -v error -y -i full_video.mp4 -i final/score.wav -filter_complex "[0:a]asplit=2[v][sc];[1:a]volume=-3dB[m];[m][sc]sidechaincompress=threshold=0.1:ratio=2:attack=20:release=300[d];[v][d]amix=inputs=2:duration=first:normalize=0,alimiter=limit=0.89:level=disabled[a]" -map 0:v -map "[a]" -c:v copy -c:a aac -b:a 256k -ar 48000 -movflags +faststart full_video_with_music.mp4
