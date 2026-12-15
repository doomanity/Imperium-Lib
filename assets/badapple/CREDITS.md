# Bad Apple data

Used by the Grave Digger loader's Bad Apple feature. The video file was supplied by the repo owner.

- **Video:** 「東方」Bad Apple!! ＰＶ「影絵」, shadow-art PV by Anira (あにら).
- **Song:** "Bad Apple!!" feat. nomico, by Alstroemeria Records, arranging ZUN's (Team Shanghai Alice) original from Touhou 4.

## Files

- `frames_64x48.txt`, `frames_96x72.txt`, `frames_128x96.txt`, `frames_160x120.txt`: the PV at 30 fps, downscaled and thresholded to black and white, stored as run lengths. The first line is `BA1 W H fps count`. Each following line is one frame: runs alternating white, black, white... in row order from the top left, first run white (may be 0), each run a little-endian base-32 varint in the alphabet `0-9A-Za-z+/` (digits 32-63 mean "more follows"). A line `=` repeats the previous frame.
- `frames_<W>x<H>_v3.txt`: the same format, cleaned before encoding: plain threshold at 128, a pixel that flips for a single frame and flips back is held, and lone pixels (differing from 7 or more of their 8 neighbours) take their neighbours' colour, in two passes. This removes stray dots and edge flicker. The loader uses these. (The earlier v2 used a brightness band that left pixels on the wrong side of moving edges, and was removed.)
- `beats.lua`: the song's tempo (138 BPM), first beat and drum sections, plus detected kick, snare and hat hits in milliseconds, each snapped to the sixteenth-note grid.
- `../sounds/badapple.mp3`: the song, taken from the same video file.
