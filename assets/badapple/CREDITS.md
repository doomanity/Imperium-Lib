# Bad Apple data

Used by the Grave Digger loader's Bad Apple feature. The video file was supplied by the repo owner.

- **Video:** 「東方」Bad Apple!! ＰＶ「影絵」, shadow-art PV by Anira (あにら).
- **Song:** "Bad Apple!!" feat. nomico, by Alstroemeria Records, arranging ZUN's (Team Shanghai Alice) original from Touhou 4.

## Files

- `frames_64x48.txt`, `frames_96x72.txt`: the PV at 30 fps, downscaled and thresholded to black and white, stored as run lengths. The first line is `BA1 W H fps count`. Each following line is one frame: runs alternating white, black, white... in row order from the top left, first run white (may be 0), each run a little-endian base-32 varint in the alphabet `0-9A-Za-z+/` (digits 32-63 mean "more follows"). A line `=` repeats the previous frame.
- `beats.lua`: drum onset times in centiseconds, detected from the song by band (kick 30-150 Hz, snare 1.5-5 kHz, hat 7-11 kHz).
- `../sounds/badapple.mp3`: the song, taken from the same video file.
