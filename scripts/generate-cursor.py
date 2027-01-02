#!/usr/bin/env python3
"""Generate a minimal rounded XCursor theme matching Wisp Shell colors.

Uses ImageMagick (`magick`) to rasterize SVGs and packs XCursor binaries directly
with no `xcursorgen` dependency.
"""

import argparse
import os
import struct
import subprocess
import tempfile

SIZES = (20, 24, 28, 32, 36, 48)
VIEWBOX = 32

# Cursor definitions: name -> (hotspot_x, hotspot_y, svg_body_fn(fill, stroke, accent))
def _shadow_filter():
    return (
        '<defs>'
        '<filter id="sh" x="-25%" y="-25%" width="150%" height="150%">'
        '<feDropShadow dx="0" dy="1.1" stdDeviation="1.0" flood-color="#000000" flood-opacity="0.32"/>'
        '</filter>'
        '</defs>'
    )


def _svg_wrap(body: str, shadow: bool = True) -> str:
    flt = _shadow_filter() if shadow else ""
    grp = '<g filter="url(#sh)">' if shadow else "<g>"
    return (
        f'<svg xmlns="http://www.w3.org/2000/svg" width="32" height="32" viewBox="0 0 {VIEWBOX} {VIEWBOX}">'
        f"{flt}{grp}{body}</g></svg>"
    )


def svg_default(fill: str, stroke: str, accent: str) -> str:
    # Minimal rounded arrow (~21px tall inside 32x32)
    path = (
        "M 7.0 5.6 "
        "C 7.0 4.6 8.1 4.1 8.9 4.7 "
        "L 23.1 16.0 "
        "C 23.9 16.6 23.6 18.0 22.5 18.2 "
        "L 15.8 19.2 "
        "C 15.2 19.3 14.7 19.6 14.4 20.0 "
        "L 10.7 25.4 "
        "C 10.1 26.3 8.7 25.8 8.7 24.7 "
        "Z"
    )
    return _svg_wrap(
        f'<path d="{path}" fill="{fill}" stroke="{stroke}" stroke-width="1.9" '
        f'stroke-linejoin="round" stroke-linecap="round"/>'
    )


def svg_pointer(fill: str, stroke: str, accent: str) -> str:
    # Compact, even rounded pointing hand with shorter index finger (~21px tall)
    body = (
        "M 11.8 15.6 "
        "L 11.8 8.6 "
        "C 11.8 6.8 15.0 6.8 15.0 8.6 "
        "L 15.0 13.6 "
        "C 15.3 12.2 17.8 12.2 18.0 13.7 "
        "L 18.0 14.2 "
        "C 18.4 12.7 20.9 12.8 21.0 14.5 "
        "L 21.0 15.2 "
        "C 21.4 13.9 23.8 14.2 23.8 15.9 "
        "L 23.8 20.0 "
        "C 23.8 23.6 21.0 25.9 17.0 25.9 "
        "C 13.6 25.9 11.2 24.3 9.8 21.9 "
        "L 7.0 17.6 "
        "C 6.0 16.0 8.2 14.3 9.7 15.7 "
        "L 11.8 17.6 "
        "Z"
    )
    return _svg_wrap(
        f'<path d="{body}" fill="{fill}" stroke="{stroke}" stroke-width="1.8" '
        f'stroke-linejoin="round" stroke-linecap="round"/>'
    )


def svg_text(fill: str, stroke: str, accent: str) -> str:
    # Minimal crisp I-beam (~20px tall to match default & pointer)
    beam = (
        "M 12.2 6.0 L 19.8 6.0 "
        "M 12.2 26.0 L 19.8 26.0 "
        "M 16.0 6.0 L 16.0 26.0"
    )
    return _svg_wrap(
        f'<path d="{beam}" fill="none" stroke="{stroke}" stroke-width="4.4" '
        f'stroke-linecap="round" stroke-linejoin="round"/>'
        f'<path d="{beam}" fill="none" stroke="{fill}" stroke-width="2.0" '
        f'stroke-linecap="round" stroke-linejoin="round"/>'
    )


def svg_crosshair(fill: str, stroke: str, accent: str) -> str:
    lines = (
        "M 16 4.5 L 16 12.2 "
        "M 16 19.8 L 16 27.5 "
        "M 4.5 16 L 12.2 16 "
        "M 19.8 16 L 27.5 16"
    )
    return _svg_wrap(
        f'<path d="{lines}" fill="none" stroke="{stroke}" stroke-width="4.2" stroke-linecap="round"/>'
        f'<path d="{lines}" fill="none" stroke="{fill}" stroke-width="1.9" stroke-linecap="round"/>'
        f'<circle cx="16" cy="16" r="1.4" fill="{accent}"/>'
    )


def _resize_svg(fill: str, stroke: str, accent: str, angle: int) -> str:
    shaft = "M 7.5 16 L 24.5 16"
    heads = "M 11.2 11.8 L 7.0 16 L 11.2 20.2 M 20.8 11.8 L 25.0 16 L 20.8 20.2"
    return _svg_wrap(
        f'<g transform="rotate({angle} 16 16)">'
        f'<path d="{shaft} {heads}" fill="none" stroke="{stroke}" stroke-width="4.6" '
        f'stroke-linecap="round" stroke-linejoin="round"/>'
        f'<path d="{shaft} {heads}" fill="none" stroke="{fill}" stroke-width="2.1" '
        f'stroke-linecap="round" stroke-linejoin="round"/>'
        f"</g>"
    )


def svg_ew_resize(fill: str, stroke: str, accent: str) -> str:
    return _resize_svg(fill, stroke, accent, 0)


def svg_ns_resize(fill: str, stroke: str, accent: str) -> str:
    return _resize_svg(fill, stroke, accent, 90)


def svg_nwse_resize(fill: str, stroke: str, accent: str) -> str:
    return _resize_svg(fill, stroke, accent, 45)


def svg_nesw_resize(fill: str, stroke: str, accent: str) -> str:
    return _resize_svg(fill, stroke, accent, -45)


def svg_all_scroll(fill: str, stroke: str, accent: str) -> str:
    paths = (
        "M 16 6 L 16 26 M 6 16 L 26 16 "
        "M 12.8 9.2 L 16 6 L 19.2 9.2 "
        "M 12.8 22.8 L 16 26 L 19.2 22.8 "
        "M 9.2 12.8 L 6 16 L 9.2 19.2 "
        "M 22.8 12.8 L 26 16 L 22.8 19.2"
    )
    return _svg_wrap(
        f'<path d="{paths}" fill="none" stroke="{stroke}" stroke-width="4.2" '
        f'stroke-linecap="round" stroke-linejoin="round"/>'
        f'<path d="{paths}" fill="none" stroke="{fill}" stroke-width="1.9" '
        f'stroke-linecap="round" stroke-linejoin="round"/>'
    )


def svg_grab(fill: str, stroke: str, accent: str) -> str:
    path = (
        "M 11.2 14.5 L 11.2 9.8 C 11.2 8.4 13.4 8.4 13.4 9.8 L 13.4 13.2 "
        "M 13.4 13.2 L 13.4 7.8 C 13.4 6.4 15.8 6.4 15.8 7.8 L 15.8 13.0 "
        "M 15.8 13.0 L 15.8 8.3 C 15.8 6.9 18.2 6.9 18.2 8.3 L 18.2 13.4 "
        "M 18.2 13.4 L 18.2 10.6 C 18.2 9.2 20.6 9.2 20.6 10.6 L 20.6 18.6 "
        "C 20.6 22.8 18.1 25.4 14.6 25.4 C 11.3 25.4 9.2 23.4 8.1 20.6 "
        "L 6.8 17.3 C 6.2 15.9 7.8 14.5 9.1 15.3 L 11.2 16.9 Z"
    )
    return _svg_wrap(
        f'<path d="{path}" fill="{fill}" stroke="{stroke}" stroke-width="1.9" '
        f'stroke-linejoin="round" stroke-linecap="round"/>'
    )


def svg_grabbing(fill: str, stroke: str, accent: str) -> str:
    path = (
        "M 10.0 13.5 C 10.0 11.6 12.6 11.6 12.6 13.2 "
        "C 12.9 11.2 15.6 11.2 15.8 13.0 "
        "C 16.2 11.2 18.8 11.2 19.0 13.2 "
        "C 19.6 11.8 22.0 12.4 22.0 14.2 L 22.0 18.8 "
        "C 22.0 22.8 19.2 25.2 15.6 25.2 C 12.2 25.2 9.6 22.8 9.2 19.2 "
        "L 8.8 16.2 C 8.6 14.8 9.3 13.9 10.0 13.5 Z"
    )
    return _svg_wrap(
        f'<path d="{path}" fill="{fill}" stroke="{stroke}" stroke-width="1.9" '
        f'stroke-linejoin="round" stroke-linecap="round"/>'
    )


def svg_not_allowed(fill: str, stroke: str, accent: str) -> str:
    return _svg_wrap(
        f'<circle cx="16" cy="16" r="9.6" fill="{fill}" stroke="{stroke}" stroke-width="2.1"/>'
        f'<circle cx="16" cy="16" r="6.8" fill="none" stroke="{accent}" stroke-width="2.2"/>'
        f'<line x1="11.2" y1="20.8" x2="20.8" y2="11.2" stroke="{accent}" stroke-width="2.2" stroke-linecap="round"/>'
    )


def svg_help(fill: str, stroke: str, accent: str) -> str:
    arrow = (
        "M 5.5 4.2 C 5.5 3.2 6.6 2.7 7.4 3.3 L 18.8 12.4 "
        "C 19.6 13.0 19.2 14.2 18.3 14.4 L 12.8 15.2 "
        "C 12.3 15.3 11.9 15.6 11.6 16.0 L 8.5 20.6 "
        "C 7.9 21.4 6.7 21.0 6.7 20.0 Z"
    )
    badge = (
        f'<circle cx="22.5" cy="22.5" r="6.5" fill="{fill}" stroke="{stroke}" stroke-width="1.8"/>'
        f'<text x="22.5" y="25.9" text-anchor="middle" font-family="Inter, sans-serif" '
        f'font-size="10.5" font-weight="700" fill="{stroke}">?</text>'
    )
    return _svg_wrap(
        f'<path d="{arrow}" fill="{fill}" stroke="{stroke}" stroke-width="1.9" '
        f'stroke-linejoin="round" stroke-linecap="round"/>' + badge
    )


def svg_wait_frame(fill: str, stroke: str, accent: str, angle: int) -> str:
    # Crisp ring with matching outer outline + inner fill track + rotating accent arc
    return _svg_wrap(
        f'<circle cx="16" cy="16" r="8.2" fill="none" stroke="{stroke}" stroke-width="5.6"/>'
        f'<circle cx="16" cy="16" r="8.2" fill="none" stroke="{fill}" stroke-width="2.6"/>'
        f'<g transform="rotate({angle} 16 16)">'
        f'<path d="M 16 7.8 A 8.2 8.2 0 0 1 24.2 16" fill="none" stroke="{accent}" '
        f'stroke-width="2.6" stroke-linecap="round"/>'
        f"</g>"
    )


def svg_progress_frame(fill: str, stroke: str, accent: str, angle: int) -> str:
    arrow = (
        "M 5.5 4.2 C 5.5 3.2 6.6 2.7 7.4 3.3 L 18.8 12.4 "
        "C 19.6 13.0 19.2 14.2 18.3 14.4 L 12.8 15.2 "
        "C 12.3 15.3 11.9 15.6 11.6 16.0 L 8.5 20.6 "
        "C 7.9 21.4 6.7 21.0 6.7 20.0 Z"
    )
    ring = (
        f'<circle cx="22.5" cy="22.5" r="5.4" fill="none" stroke="{stroke}" stroke-width="4.2"/>'
        f'<circle cx="22.5" cy="22.5" r="5.4" fill="none" stroke="{fill}" stroke-width="2.0"/>'
        f'<g transform="rotate({angle} 22.5 22.5)">'
        f'<path d="M 22.5 17.1 A 5.4 5.4 0 0 1 27.9 22.5" fill="none" stroke="{accent}" '
        f'stroke-width="2.0" stroke-linecap="round"/>'
        f"</g>"
    )
    return _svg_wrap(
        f'<path d="{arrow}" fill="{fill}" stroke="{stroke}" stroke-width="1.9" '
        f'stroke-linejoin="round" stroke-linecap="round"/>' + ring
    )


STATIC_CURSORS = {
    "default": (7, 5, svg_default),
    "pointer": (13, 8, svg_pointer),
    "text": (16, 16, svg_text),
    "crosshair": (16, 16, svg_crosshair),
    "ew-resize": (16, 16, svg_ew_resize),
    "ns-resize": (16, 16, svg_ns_resize),
    "nwse-resize": (16, 16, svg_nwse_resize),
    "nesw-resize": (16, 16, svg_nesw_resize),
    "all-scroll": (16, 16, svg_all_scroll),
    "grab": (15, 15, svg_grab),
    "grabbing": (15, 15, svg_grabbing),
    "not-allowed": (16, 16, svg_not_allowed),
    "help": (6, 4, svg_help),
}

ANIMATED_CURSORS = {
    "wait": (16, 16, svg_wait_frame),
    "progress": (6, 4, svg_progress_frame),
}

SYMLINKS = {
    "default": ["left_ptr", "arrow", "top_left_arrow", "context-menu", "copy", "alias", "dnd-copy", "dnd-link"],
    "pointer": ["hand2", "hand1", "hand", "pointing_hand", "link"],
    "text": ["xterm", "ibeam", "vertical-text"],
    "crosshair": ["cross", "tcross", "plus", "cell", "color-picker"],
    "ew-resize": ["sb_h_double_arrow", "h_double_arrow", "col-resize", "e-resize", "w-resize", "left_side", "right_side", "size_hor", "split_h"],
    "ns-resize": ["sb_v_double_arrow", "v_double_arrow", "row-resize", "n-resize", "s-resize", "top_side", "bottom_side", "size_ver", "split_v"],
    "nwse-resize": ["bd_double_arrow", "nw-resize", "se-resize", "top_left_corner", "bottom_right_corner", "size_fdiag"],
    "nesw-resize": ["fd_double_arrow", "ne-resize", "sw-resize", "top_right_corner", "bottom_left_corner", "size_bdiag"],
    "all-scroll": ["fleur", "move", "size_all", "dnd-move"],
    "grab": ["openhand"],
    "grabbing": ["closedhand", "dnd-none"],
    "not-allowed": ["no-drop", "forbidden", "crossed_circle", "circle"],
    "help": ["question_arrow", "whats_this", "left_ptr_help"],
    "wait": ["watch"],
    "progress": ["left_ptr_watch", "half-busy"],
}


def _rgba_to_premul_bgra(rgba: bytes) -> bytes:
    # Convert straight RGBA -> premultiplied little-endian BGRA (XCursor ARGB uint32)
    out = bytearray(len(rgba))
    for i in range(0, len(rgba), 4):
        r, g, b, a = rgba[i], rgba[i + 1], rgba[i + 2], rgba[i + 3]
        if a == 255:
            out[i] = b
            out[i + 1] = g
            out[i + 2] = r
            out[i + 3] = 255
        elif a > 0:
            out[i] = (b * a + 127) // 255
            out[i + 1] = (g * a + 127) // 255
            out[i + 2] = (r * a + 127) // 255
            out[i + 3] = a
    return bytes(out)


def render_svg_sizes(svg_text: str, sizes: tuple[int, ...], tmpdir: str, tag: str, preview_path: str = "") -> dict[int, bytes]:
    svg_path = os.path.join(tmpdir, f"{tag}.svg")
    with open(svg_path, "w", encoding="utf-8") as f:
        f.write(svg_text)

    # Single ImageMagick invocation clones the rasterized SVG for every size (+ optional 96x96 preview)
    cmd = ["magick", "-background", "none", "-density", "256", svg_path]
    raw_paths = {}
    for size in sizes:
        raw_path = os.path.join(tmpdir, f"{tag}_{size}.rgba")
        raw_paths[size] = raw_path
        cmd += ["(", "+clone", "-resize", f"{size}x{size}", "-depth", "8", "-write", f"rgba:{raw_path}", "+delete", ")"]
    if preview_path:
        cmd += ["-resize", "96x96", preview_path]
    else:
        cmd += ["null:"]

    subprocess.run(cmd, check=True, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)

    result = {}
    for size, raw_path in raw_paths.items():
        with open(raw_path, "rb") as f:
            result[size] = _rgba_to_premul_bgra(f.read())
    return result


def write_xcursor(path: str, images: list[tuple[int, int, int, int, int, bytes]]) -> None:
    """images: list of (nominal_size, width, height, xhot, yhot, bgra_premul_bytes, delay_ms)."""
    header_size = 16
    toc_size = 12 * len(images)
    offset = header_size + toc_size

    toc = bytearray()
    chunks = bytearray()
    for nominal, size, xhot, yhot, delay, pixels in images:
        toc += struct.pack("<III", 0xFFFD0002, nominal, offset)
        chunk_hdr = struct.pack(
            "<IIIIIIIII",
            36,
            0xFFFD0002,
            nominal,
            1,
            size,
            size,
            xhot,
            yhot,
            delay,
        )
        chunks += chunk_hdr + pixels
        offset += len(chunk_hdr) + len(pixels)

    header = struct.pack("<4sIII", b"Xcur", header_size, 0x10000, len(images))
    with open(path, "wb") as f:
        f.write(header)
        f.write(toc)
        f.write(chunks)


def extract_xcursor_png(xcursor_path: str, out_png: str, tmpdir: str, tag: str) -> bool:
    try:
        with open(xcursor_path, "rb") as f:
            data = f.read()
        if len(data) < 16 or data[:4] != b"Xcur":
            return False
        _, header_size, _, ntoc = struct.unpack_from("<4sIII", data, 0)
        best = None
        for i in range(ntoc):
            off = header_size + i * 12
            if off + 12 > len(data):
                break
            ctype, subtype, pos = struct.unpack_from("<III", data, off)
            if ctype != 0xFFFD0002 or pos + 36 > len(data):
                continue
            _, _, _, _, width, height, _, _, _ = struct.unpack_from("<IIIIIIIII", data, pos)
            if width <= 0 or height <= 0:
                continue
            score = abs(subtype - 48)
            if best is None or score < best[0]:
                best = (score, pos, width, height)
        if best is None:
            return False
        _, pos, width, height = best
        px_start = pos + 36
        px_len = width * height * 4
        if px_start + px_len > len(data):
            return False
        bgra = data[px_start : px_start + px_len]
        rgba = bytearray(px_len)
        for i in range(0, px_len, 4):
            b, g, r, a = bgra[i], bgra[i + 1], bgra[i + 2], bgra[i + 3]
            if a == 255:
                rgba[i] = r
                rgba[i + 1] = g
                rgba[i + 2] = b
                rgba[i + 3] = 255
            elif a > 0:
                rgba[i] = min(255, (r * 255 + a // 2) // a)
                rgba[i + 1] = min(255, (g * 255 + a // 2) // a)
                rgba[i + 2] = min(255, (b * 255 + a // 2) // a)
                rgba[i + 3] = a
        raw_path = os.path.join(tmpdir, f"ext_{tag}.rgba")
        with open(raw_path, "wb") as f:
            f.write(rgba)
        subprocess.run(
            ["magick", "-size", f"{width}x{height}", "-depth", "8", f"rgba:{raw_path}", "-resize", "96x96", out_png],
            check=True,
            stdout=subprocess.DEVNULL,
            stderr=subprocess.DEVNULL,
        )
        return True
    except Exception:
        return False


def extract_theme_previews(theme_name: str, out_dir: str) -> None:
    os.makedirs(out_dir, exist_ok=True)
    roots = (
        os.path.expanduser("~/.icons"),
        os.path.expanduser("~/.local/share/icons"),
        "/usr/share/icons",
    )
    cursors_dir = None
    for root in roots:
        cand = os.path.join(root, theme_name, "cursors")
        if os.path.isdir(cand):
            cursors_dir = cand
            break
    # Clear old previews so missing glyphs never show stale images
    for slot in ("default", "pointer", "text", "wait"):
        p = os.path.join(out_dir, f"{slot}.png")
        if os.path.exists(p):
            os.unlink(p)
    if not cursors_dir:
        return
    mapping = {
        "default": ("default", "left_ptr", "arrow"),
        "pointer": ("pointer", "hand2", "hand1", "pointing_hand"),
        "text": ("text", "xterm", "ibeam"),
        "wait": ("wait", "watch", "left_ptr_watch"),
    }
    with tempfile.TemporaryDirectory(prefix="wisp-cursor-prev-") as tmpdir:
        for slot, candidates in mapping.items():
            for cand in candidates:
                path = os.path.join(cursors_dir, cand)
                if os.path.isfile(path):
                    if extract_xcursor_png(path, os.path.join(out_dir, f"{slot}.png"), tmpdir, slot):
                        break


def build_theme(fill: str, stroke: str, accent: str, out_dir: str) -> None:
    cursors_dir = os.path.join(out_dir, "cursors")
    previews_dir = os.path.join(out_dir, "previews")
    os.makedirs(cursors_dir, exist_ok=True)
    os.makedirs(previews_dir, exist_ok=True)

    with tempfile.TemporaryDirectory(prefix="wisp-cursor-") as tmpdir:
        for name, (hx, hy, fn) in STATIC_CURSORS.items():
            svg = fn(fill, stroke, accent)
            prev_path = os.path.join(previews_dir, f"{name}.png") if name in ("default", "pointer", "text") else ""
            rendered = render_svg_sizes(svg, SIZES, tmpdir, name, prev_path)
            images = []
            for size in SIZES:
                scale = size / VIEWBOX
                images.append((size, size, round(hx * scale), round(hy * scale), 0, rendered[size]))
            write_xcursor(os.path.join(cursors_dir, name), images)

        frames = 8
        delay_ms = 90
        for name, (hx, hy, fn) in ANIMATED_CURSORS.items():
            images = []
            for frame_idx in range(frames):
                angle = frame_idx * (360 // frames)
                svg = fn(fill, stroke, accent, angle)
                prev_path = os.path.join(previews_dir, "wait.png") if (name == "wait" and frame_idx == 0) else ""
                rendered = render_svg_sizes(svg, SIZES, tmpdir, f"{name}_{frame_idx}", prev_path)
                for size in SIZES:
                    scale = size / VIEWBOX
                    images.append((size, size, round(hx * scale), round(hy * scale), delay_ms, rendered[size]))
            write_xcursor(os.path.join(cursors_dir, name), images)

    # Create standard aliases
    for target, aliases in SYMLINKS.items():
        for alias in aliases:
            link_path = os.path.join(cursors_dir, alias)
            if os.path.lexists(link_path):
                os.unlink(link_path)
            os.symlink(target, link_path)

    with open(os.path.join(out_dir, "index.theme"), "w", encoding="utf-8") as f:
        f.write("[Icon Theme]\nName=Wisp Cursor\nComment=Minimal rounded cursor matching Wisp Shell\n")


def _style_colors(style: str, fill: str, stroke: str, accent: str, bg: str) -> tuple[str, str, str]:
    if style == "accent":
        return fill, accent, accent
    if style == "primary":
        return accent, bg, stroke
    return fill, stroke, accent


def main() -> None:
    parser = argparse.ArgumentParser(description="Build Wisp minimal XCursor theme")
    parser.add_argument("--fill", default="#1b211f", help="Cursor body fill color")
    parser.add_argument("--stroke", default="#dee4e0", help="Cursor outline color")
    parser.add_argument("--accent", default="#84d6c2", help="Accent color for spinner/crosshair/forbidden")
    parser.add_argument("--style", choices=("minimal", "accent", "primary"), default="minimal")
    parser.add_argument("--all-styles", action="store_true", help="Build minimal, accent, and primary themes under --out")
    parser.add_argument("--bg", default="#0e1513", help="Theme background color (used by primary style)")
    parser.add_argument("--extract-theme", default="", help="Extract previews from an installed cursor theme")
    parser.add_argument("--out", default=os.path.expanduser("~/.icons/wisp-cursor"))
    args = parser.parse_args()

    if args.extract_theme:
        extract_theme_previews(args.extract_theme, args.out)
        return

    if args.all_styles:
        for style_name in ("minimal", "accent", "primary"):
            s_fill, s_stroke, s_accent = _style_colors(style_name, args.fill, args.stroke, args.accent, args.bg)
            build_theme(s_fill, s_stroke, s_accent, os.path.join(args.out, f"wisp-cursor-{style_name}"))
        return

    fill, stroke, accent = _style_colors(args.style, args.fill, args.stroke, args.accent, args.bg)
    build_theme(fill, stroke, accent, args.out)


if __name__ == "__main__":
    main()
