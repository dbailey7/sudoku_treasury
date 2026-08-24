"""
Generates assets/icon.png and windows/runner/resources/app_icon.ico
for David's Sudoku Treasury.

Design: dark-blue background, bold 3x3 sudoku box grid (white lines),
inner 9x9 thin grid, a handful of white digits scattered in cells.
"""

from PIL import Image, ImageDraw, ImageFont
import os, math

# ── palette ──────────────────────────────────────────────────────────────────
BG      = (255, 255, 255)  # white, matches wordle_guesser/timecard_utility/tongue_tipper
THICK   = (30,  60, 110)   # deep navy-blue — box-border lines
THIN    = (95, 130, 180)   # medium blue — inner cell lines
DIGIT   = (30,  60, 110)   # deep navy-blue — digit colour

# digits to show: (box_row 0-2, box_col 0-2, cell_row 0-2, cell_col 0-2, digit)
DIGITS = [
    (0, 0, 0, 2, '5'),
    (0, 1, 1, 0, '3'),
    (0, 2, 0, 1, '9'),
    (1, 0, 2, 2, '7'),
    (1, 1, 1, 1, '1'),   # centre cell
    (1, 2, 0, 0, '4'),
    (2, 0, 1, 2, '6'),
    (2, 1, 2, 0, '8'),
    (2, 2, 2, 1, '2'),
]

def draw_icon(size: int) -> Image.Image:
    img  = Image.new('RGBA', (size, size), BG + (255,))
    draw = ImageDraw.Draw(img)

    margin     = max(2, round(size * 0.06))
    grid_size  = size - 2 * margin
    cell       = grid_size / 9
    box        = grid_size / 3
    thick_w    = max(2, round(size * 0.045))
    thin_w     = max(1, round(size * 0.015))

    # ── thin inner cell lines ────────────────────────────────────────────────
    for i in range(10):
        if i % 3 == 0:
            continue
        x = margin + i * cell
        draw.line([(x, margin), (x, margin + grid_size)], fill=THIN, width=thin_w)
        y = margin + i * cell
        draw.line([(margin, y), (margin + grid_size, y)], fill=THIN, width=thin_w)

    # ── thick box-border lines ───────────────────────────────────────────────
    for i in range(4):
        x = margin + i * box
        draw.line([(x, margin), (x, margin + grid_size)], fill=THICK, width=thick_w)
        y = margin + i * box
        draw.line([(margin, y), (margin + grid_size, y)], fill=THICK, width=thick_w)

    # ── digits ───────────────────────────────────────────────────────────────
    font_size = max(6, round(cell * 0.62))
    font = None
    for font_path in [
        r"C:\Windows\Fonts\arialbd.ttf",
        r"C:\Windows\Fonts\arial.ttf",
    ]:
        if os.path.exists(font_path):
            try:
                font = ImageFont.truetype(font_path, font_size)
                break
            except Exception:
                pass

    for (br, bc, cr, cc, ch) in DIGITS:
        cx = margin + (bc * 3 + cc + 0.5) * cell
        cy = margin + (br * 3 + cr + 0.5) * cell
        if font:
            bb = draw.textbbox((0, 0), ch, font=font)
            tw, th = bb[2] - bb[0], bb[3] - bb[1]
            draw.text((cx - tw / 2 - bb[0], cy - th / 2 - bb[1]),
                      ch, fill=DIGIT, font=font)
        else:
            draw.text((cx, cy), ch, fill=DIGIT, anchor='mm')

    return img


def draw_icon_foreground(canvas: int) -> Image.Image:
    """Grid at 70% of canvas on transparent background — floats over white adaptive bg."""
    grid_size = round(canvas * 0.70)
    grid_img  = draw_icon(grid_size)
    img = Image.new('RGBA', (canvas, canvas), (0, 0, 0, 0))
    offset = (canvas - grid_size) // 2
    img.paste(grid_img, (offset, offset), grid_img)
    return img


IOS_ICONS = [
    ('Icon-App-20x20@1x.png',       20),
    ('Icon-App-20x20@2x.png',       40),
    ('Icon-App-20x20@3x.png',       60),
    ('Icon-App-29x29@1x.png',       29),
    ('Icon-App-29x29@2x.png',       58),
    ('Icon-App-29x29@3x.png',       87),
    ('Icon-App-40x40@1x.png',       40),
    ('Icon-App-40x40@2x.png',       80),
    ('Icon-App-40x40@3x.png',      120),
    ('Icon-App-60x60@2x.png',      120),
    ('Icon-App-60x60@3x.png',      180),
    ('Icon-App-76x76@1x.png',       76),
    ('Icon-App-76x76@2x.png',      152),
    ('Icon-App-83.5x83.5@2x.png',  167),
    ('Icon-App-1024x1024@1x.png', 1024),
]


def main():
    script_dir = os.path.dirname(os.path.abspath(__file__))
    root       = os.path.dirname(script_dir)

    sizes = [16, 32, 48, 64, 128, 256]
    frames = [draw_icon(s) for s in sizes]

    ico_path = os.path.join(root, 'windows', 'runner', 'resources', 'app_icon.ico')
    frames[0].save(ico_path, format='ICO',
                   sizes=[(s, s) for s in sizes],
                   append_images=frames[1:])
    print(f'Wrote {ico_path}')

    png_path = os.path.join(root, 'assets', 'icon.png')
    frames[-1].save(png_path, format='PNG')
    print(f'Wrote {png_path}')

    fg_path = os.path.join(root, 'assets', 'icon_foreground.png')
    draw_icon_foreground(384).save(fg_path, format='PNG')
    print(f'Wrote {fg_path}')

    ios_dir = os.path.join(root, 'ios', 'Runner', 'Assets.xcassets',
                           'AppIcon.appiconset')
    for filename, size in IOS_ICONS:
        img = draw_icon(size).convert('RGB')  # iOS requires no alpha
        img.save(os.path.join(ios_dir, filename), format='PNG')
    print(f'Wrote {len(IOS_ICONS)} iOS icons to {ios_dir}')


if __name__ == '__main__':
    main()
