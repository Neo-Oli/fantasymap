#!/bin/bash
set -eu

root=$(cd "$(dirname "$0")/.." && pwd)
NOPROGRESS=true python3 - "$root" <<'PY'
import math
from pathlib import Path
import subprocess
import sys
import tempfile

root = Path(sys.argv[1])
with tempfile.TemporaryDirectory() as tmp:
    source = Path(tmp) / "labels.map"
    source.write_text("(A.g)\n(A.g)\n")
    for scale in (22.35, 44.7):
        for cropped in (False, True):
            coordinates = ["0", "1", "1", "3"] if cropped else []
            script = subprocess.check_output(
                [sys.executable, str(root / "map.py"), "-iS", str(scale),
                 str(source), *coordinates],
                text=True,
            )
            # Inspect lossless pixels rather than lossy WebP compression.
            script = script.replace("-write webp:-", "-depth 8 -write pam:-")
            image = subprocess.check_output(
                ["magick", "-script", "-"], input=script.encode()
            )
            header, pixels = image.split(b"ENDHDR\n", 1)
            fields = dict(line.split() for line in header.splitlines()[1:])
            width = int(fields[b"WIDTH"])
            height = int(fields[b"HEIGHT"])
            depth = int(fields[b"DEPTH"])
            cellwidth = scale * 0.5755
            cellheight = scale * 1.15
            for row in range(2):
                bounds = []
                for column in range(3):
                    x = (column + (0 if cropped else 1)) * cellwidth - 1
                    ys = []
                    for y in range(math.ceil(row * cellheight),
                                   min(math.ceil((row + 1) * cellheight), height)):
                        for xx in range(max(0, math.ceil(x)),
                                        min(math.ceil(x + cellwidth), width)):
                            offset = (y * width + xx) * depth
                            if (max(pixels[offset:offset + 3]) < 64
                                    and (depth == 3 or pixels[offset + 3] > 127)):
                                ys.append(y)
                    assert ys, (scale, cropped, row, column, "missing glyph")
                    bounds.append((min(ys), max(ys)))
                letter, period, descender = bounds
                context = (scale, cropped, row, bounds)
                assert period[0] > letter[0], context
                assert abs(period[1] - letter[1]) <= 1, context
                assert descender[1] > period[1], context
PY
