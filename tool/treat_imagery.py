"""One pass, applied to every photograph in assets/imagery.

The set has to read as one set: a square, 1200 px, graded toward the paper and
coral palette the app is drawn in. Originals stay beside the treated files, so
any treated file can be traced back to the photograph it came from and derived
again by running this script.

    python3 tool/treat_imagery.py <source.jpg> <out.jpg>
"""
import sys

from PIL import Image, ImageEnhance

SIDE = 1200
WARMTH = (1.03, 1.00, 0.96)   # red lifted, blue eased
LIFT = (4, 0, -2)
SATURATION = 0.96
CONTRAST = 1.04
QUALITY = 88


def treat(source: str, out: str) -> None:
    image = Image.open(source).convert("RGB")
    side = min(image.size)
    left = (image.width - side) // 2
    top = (image.height - side) // 2
    image = image.crop((left, top, left + side, top + side))
    image = image.resize((SIDE, SIDE), Image.LANCZOS)
    image = ImageEnhance.Color(image).enhance(SATURATION)
    image = ImageEnhance.Contrast(image).enhance(CONTRAST)

    channels = image.split()
    graded = []
    for channel, gain, lift in zip(channels, WARMTH, LIFT):
        table = [max(0, min(255, int(value * gain + lift))) for value in range(256)]
        graded.append(channel.point(table))
    Image.merge("RGB", graded).save(out, "JPEG", quality=QUALITY, optimize=True)


if __name__ == "__main__":
    treat(sys.argv[1], sys.argv[2])
    print(f"{sys.argv[2]} written")
