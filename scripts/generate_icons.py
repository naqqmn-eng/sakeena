import math
import os
from PIL import Image, ImageDraw

BASE_DIR = "/working_dir/c_4b037a6c81d9c632/sakeena"

# Muted olive green & calm dark surface
BG_COLOR = (20, 23, 20, 255)        # #141714
PRIMARY_OLIVE = (118, 140, 104, 255) # #768C68
SOFT_OLIVE = (158, 178, 144, 255)    # #9EB290
TRACK_OLIVE = (52, 61, 48, 255)      # #343D30


def draw_sakeena_motif(size: int, with_background: bool = True) -> Image.Image:
    """Draws a minimalist, calm geometric Tasbeeh ring & crescent-bead motif."""
    scale = 4  # Supersampling for crisp anti-aliasing
    s = size * scale
    bg = BG_COLOR if with_background else (0, 0, 0, 0)
    img = Image.new("RGBA", (s, s), bg)
    draw = ImageDraw.Draw(img)

    cx, cy = s / 2, s / 2

    # Proportions: keep inside safe zone (66%) for adaptive icons
    ring_radius = s * (0.28 if not with_background else 0.31)
    stroke = max(2, int(s * 0.042))

    # Subtle outer track circle
    bbox = [
        cx - ring_radius,
        cy - ring_radius,
        cx + ring_radius,
        cy + ring_radius,
    ]
    draw.ellipse(bbox, outline=TRACK_OLIVE, width=stroke)

    # Open calm arc (representing completeness & continuity)
    draw.arc(bbox, start=-60, end=230, fill=PRIMARY_OLIVE, width=stroke)

    # Top focal bead (Tasbeeh head bead)
    angle_rad = math.radians(-90)
    bx = cx + ring_radius * math.cos(angle_rad)
    by = cy + ring_radius * math.sin(angle_rad)
    bead_r = s * 0.052
    draw.ellipse(
        [bx - bead_r, by - bead_r, bx + bead_r, by + bead_r],
        fill=SOFT_OLIVE,
    )

    # Subtle inner dot (center of stillness / سكينة)
    inner_r = s * 0.068
    draw.ellipse(
        [cx - inner_r, cy - inner_r, cx + inner_r, cy + inner_r],
        fill=PRIMARY_OLIVE,
    )

    return img.resize((size, size), Image.Resampling.LANCZOS)


def main() -> None:
    os.makedirs(f"{BASE_DIR}/assets/icons", exist_ok=True)
    master = draw_sakeena_motif(1024, with_background=True)
    master.save(f"{BASE_DIR}/assets/icons/sakeena_icon.png")

    densities = {
        "mdpi": (48, 108),
        "hdpi": (72, 162),
        "xhdpi": (96, 216),
        "xxhdpi": (144, 324),
        "xxxhdpi": (192, 432),
    }

    res_dir = f"{BASE_DIR}/android/app/src/main/res"
    for density, (legacy_px, adaptive_px) in densities.items():
        mdir = f"{res_dir}/mipmap-{density}"
        os.makedirs(mdir, exist_ok=True)

        # Legacy square launcher icon with subtle rounded feel
        legacy_img = draw_sakeena_motif(legacy_px, with_background=True)
        legacy_img.save(f"{mdir}/ic_launcher.png")

        # Legacy round launcher icon
        round_img = Image.new("RGBA", (legacy_px, legacy_px), (0, 0, 0, 0))
        mask = Image.new("L", (legacy_px, legacy_px), 0)
        ImageDraw.Draw(mask).ellipse(
            [0, 0, legacy_px - 1, legacy_px - 1], fill=255
        )
        round_img.paste(legacy_img, (0, 0), mask)
        round_img.save(f"{mdir}/ic_launcher_round.png")

        # Adaptive foreground (transparent background, safe-zone motif)
        fg_img = draw_sakeena_motif(adaptive_px, with_background=False)
        fg_img.save(f"{mdir}/ic_launcher_foreground.png")

    print("Generated all Sakeena icons successfully.")


if __name__ == "__main__":
    main()
