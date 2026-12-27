#!/usr/bin/env python3
"""Apply BYTE & FIX's responsive 16:9 browser frame to a Godot Web export."""

from pathlib import Path
import sys

marker = "BYTEFIX_CENTERED_WEB_CANVAS"
canvas_marker = "BYTEFIX_CANVAS_RESOLUTION"
css = """
/* BYTEFIX_CENTERED_WEB_CANVAS: center and scale the fixed 16:9 game surface. */
html, body {
  width: 100%;
  height: 100%;
  min-height: 100vh;
  min-height: 100dvh;
  margin: 0;
  padding: 0;
  overflow: hidden;
}
body {
  display: grid;
  place-items: center;
  background: #17191d;
  touch-action: none;
}
#canvas {
  width: min(100vw, calc(100dvh * 16 / 9)) !important;
  height: min(100dvh, calc(100vw * 9 / 16)) !important;
  aspect-ratio: 16 / 9;
  object-fit: contain;
  max-width: 100vw;
  max-height: 100dvh;
  display: block;
}
"""

def main() -> None:
    if len(sys.argv) != 2:
        raise SystemExit("usage: prepare_web_export.py PATH_TO_INDEX_HTML")
    path = Path(sys.argv[1])
    html = path.read_text(encoding="utf-8")
    if '"canvasResizePolicy":2' in html:
        html = html.replace('"canvasResizePolicy":2', '"canvasResizePolicy":0', 1)
    elif '"canvasResizePolicy":0' not in html:
        raise SystemExit(f"could not find Godot canvas resize policy in {path}")
    if marker not in html:
        close_style = "\t\t</style>"
        if close_style not in html:
            raise SystemExit(f"could not find Godot style block in {path}")
        html = html.replace(close_style, css + close_style, 1)
    if canvas_marker not in html:
        canvas_close = "\t\t</canvas>"
        if canvas_close not in html:
            raise SystemExit(f"could not find Godot canvas element in {path}")
        setup = "\n\t\t<script>\n\t\t// BYTEFIX_CANVAS_RESOLUTION: preserve the project's 1280x720 render ratio.\n\t\tdocument.getElementById('canvas').width = 1280;\n\t\tdocument.getElementById('canvas').height = 720;\n\t\t</script>"
        html = html.replace(canvas_close, canvas_close + setup, 1)
    path.write_text(html, encoding="utf-8")

if __name__ == "__main__":
    main()
