"""Scale Penpot store exports and composite the two Chinese promo boards.

Raw boards live in docs/store-screenshots/_raw/{ios,android,ipad}.
Outputs replace the light screenshots under docs/store-screenshots/.
"""

from pathlib import Path

from PIL import Image, ImageDraw, ImageFilter, ImageFont

ROOT = Path(__file__).resolve().parents[2]
RAW = ROOT / "docs" / "store-screenshots" / "_raw"
OUT = ROOT / "docs" / "store-screenshots"
FONT_PATH = ROOT / "assets" / "fonts" / "NotoSansSC-Variable.ttf"

CANVAS = (0xF4, 0xF7, 0xF6)
INK = (0x16, 0x2E, 0x2B)
ACTION = (0x08, 0x7F, 0x70)
SLOGAN = "随手拍摄，OCR 整理资料"

DEVICE = {
    "iphone-6.9": ("ios", (1320, 2868)),
    "iphone-6.5": ("ios", (1284, 2778)),
    "play-phone": ("android", (1080, 2400)),
    "ipad-13": ("ipad", (2064, 2752)),
}
SLUGS = ("01-capture", "02-library", "03-detail", "04-settings")


def flatten(image: Image.Image) -> Image.Image:
    if image.mode == "RGB":
        return image
    rgba = image.convert("RGBA")
    base = Image.new("RGB", rgba.size, CANVAS)
    base.paste(rgba, mask=rgba.getchannel("A"))
    return base


def fit(image: Image.Image, size: tuple[int, int]) -> Image.Image:
    return flatten(image).resize(size, Image.Resampling.LANCZOS)


def load_font(size: int, weight: int = 700) -> ImageFont.FreeTypeFont:
    font = ImageFont.truetype(str(FONT_PATH), size)
    font.set_variation_by_axes([weight])
    return font


def phone_card(shot: Image.Image, width: int, radius: int) -> Image.Image:
    height = round(width * shot.height / shot.width)
    image = fit(shot, (width, height)).convert("RGBA")
    mask = Image.new("L", image.size, 0)
    ImageDraw.Draw(mask).rounded_rectangle(
        (0, 0, width - 1, height - 1),
        radius=radius,
        fill=255,
    )
    image.putalpha(mask)
    pad = 72
    plate = Image.new("RGBA", (width + pad * 2, height + pad * 2), (0, 0, 0, 0))
    shadow = Image.new("RGBA", plate.size, (0, 0, 0, 0))
    ImageDraw.Draw(shadow).rounded_rectangle(
        (pad, pad + 18, pad + width, pad + height + 18),
        radius=radius,
        fill=(*INK, 48),
    )
    plate.alpha_composite(shadow.filter(ImageFilter.GaussianBlur(28)))
    plate.alpha_composite(image, (pad, pad))
    return plate


def paste_card(canvas: Image.Image, card: Image.Image, x: int, y: int) -> None:
    canvas.paste(card, (x, y), card)


def draw_slogan(canvas: Image.Image, x: int, size: int, max_width: int) -> None:
    font = load_font(size)
    text = SLOGAN
    while font.getlength(text) > max_width and size > 48:
        size -= 4
        font = load_font(size)
    bbox = font.getbbox(text)
    y = (canvas.height - (bbox[3] - bbox[1])) // 2 - bbox[1]
    ImageDraw.Draw(canvas).text((x, y), text, font=font, fill=ACTION)


def search_results(phone: Image.Image) -> Image.Image:
    canvas = Image.new("RGB", (3840, 2560), CANVAS)
    card = phone_card(phone, 860, 78)
    # Keep the device inside a ~6% inset so store cropping does not clip it.
    paste_card(canvas, card, 3840 - 220 - card.width, (2560 - card.height) // 2)
    draw_slogan(canvas, 240, 92, 2100)
    return canvas


def product_header(phone: Image.Image) -> Image.Image:
    canvas = Image.new("RGB", (3840, 1646), CANVAS)
    card = phone_card(phone, 520, 48)
    # 21:9 headers are cropped at the sides; keep the phone inside x=480..3360.
    paste_card(canvas, card, 2680, (1646 - card.height) // 2)
    draw_slogan(canvas, 640, 80, 1800)
    return canvas


def main() -> None:
    phones = {}
    for folder, (source, size) in DEVICE.items():
        dest = OUT / folder
        dest.mkdir(parents=True, exist_ok=True)
        for slug in SLUGS:
            image = fit(Image.open(RAW / source / f"{slug}.png"), size)
            if image.mode != "RGB":
                raise SystemExit(f"{folder}/{slug} still has alpha")
            image.save(dest / f"{slug}.png", optimize=True)
            print(f"{folder}/{slug}.png {image.size}")
            if folder == "iphone-6.9" and slug == "01-capture":
                phones["capture"] = Image.open(RAW / source / f"{slug}.png")

    search = search_results(phones["capture"])
    header = product_header(phones["capture"])
    search.save(OUT / "creative" / "search-results-zh.png", optimize=True)
    header.save(OUT / "creative" / "product-page-header-zh.png", optimize=True)
    print("creative/search-results-zh.png", search.size, search.mode)
    print("creative/product-page-header-zh.png", header.size, header.mode)


if __name__ == "__main__":
    main()
