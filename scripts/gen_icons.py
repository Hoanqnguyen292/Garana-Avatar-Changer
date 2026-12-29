"""Generate Android and iOS icon assets from icon-android.png / icon-apple.png.

Requires Pillow (only needed when changing the artwork or icon layout).
The generated PNG/JPG files are committed; the Android and iOS builds
themselves do not need Python.
"""

from pathlib import Path

from PIL import Image, ImageDraw

ROOT = Path(__file__).resolve().parents[1]
ANDROID_ICON = ROOT / "icon-android.png"
APPLE_ICON = ROOT / "icon-apple.png"

ANDROID_FOREGROUND = (
    ROOT / "android" / "app" / "src" / "main" / "res" / "drawable-xxxhdpi"
    / "ic_launcher_foreground.png"
)
ANDROID_AVATAR = (
    ROOT / "android" / "app" / "src" / "main" / "res" / "drawable-nodpi"
    / "app_avatar.jpg"
)
DOCS_AVATAR = ROOT / "docs" / "app-avatar.jpg"
IOS_APPICON = (
    ROOT / "ios" / "GaranaAvatar" / "Assets.xcassets" / "AppIcon.appiconset"
    / "AppIcon-1024.png"
)
IOS_AVATAR = (
    ROOT / "ios" / "GaranaAvatar" / "Assets.xcassets" / "AppAvatar.imageset"
    / "AppAvatar.jpg"
)

# Canvas: 108dp adaptive icon foreground at xxxhdpi (4 px/dp = 432 px).
# The launcher masks the central 72dp (288 px); keep the complete rounded
# square artwork inside that viewport on a matching black background.
ADAPTIVE_CANVAS = 432
ADAPTIVE_ART = 264
LEGACY_ICON_SIZES = {
    "mdpi": 48,
    "hdpi": 72,
    "xhdpi": 96,
    "xxhdpi": 144,
    "xxxhdpi": 192,
}


def center_square(image: Image.Image, zoom: float = 1.0) -> Image.Image:
    width, height = image.size
    side = min(width, height)
    side = max(1, int(round(side / zoom)))
    left = (width - side) // 2
    top = (height - side) // 2
    return image.crop((left, top, left + side, top + side))


def flatten(image: Image.Image, color: tuple[int, int, int] = (0, 0, 0)) -> Image.Image:
    if image.mode == "RGB":
        return image
    rgba = image.convert("RGBA")
    background = Image.new("RGBA", rgba.size, color + (255,))
    return Image.alpha_composite(background, rgba).convert("RGB")


def main() -> None:
    android = Image.open(ANDROID_ICON).convert("RGBA")
    apple = Image.open(APPLE_ICON).convert("RGBA")

    # Android adaptive launcher foreground (transparent canvas, artwork centred).
    canvas = Image.new("RGBA", (ADAPTIVE_CANVAS, ADAPTIVE_CANVAS), (0, 0, 0, 0))
    art = android.resize((ADAPTIVE_ART, ADAPTIVE_ART), Image.Resampling.LANCZOS)
    offset = (ADAPTIVE_CANVAS - ADAPTIVE_ART) // 2
    canvas.paste(art, (offset, offset), art)
    ANDROID_FOREGROUND.parent.mkdir(parents=True, exist_ok=True)
    canvas.save(ANDROID_FOREGROUND, optimize=True)

    # Legacy launcher icons for Android 7.0/7.1 (API 24-25), which do not
    # support adaptive icons. Keep the round variant masked to a circle.
    legacy_base = flatten(
        center_square(android).resize((512, 512), Image.Resampling.LANCZOS)
    ).convert("RGBA")
    for density, size in LEGACY_ICON_SIZES.items():
        mipmap = ROOT / "android" / "app" / "src" / "main" / "res" / f"mipmap-{density}"
        mipmap.mkdir(parents=True, exist_ok=True)
        square = legacy_base.resize((size, size), Image.Resampling.LANCZOS)
        square.save(mipmap / "ic_launcher.png", optimize=True)
        round_icon = Image.new("RGBA", (size, size), (0, 0, 0, 0))
        mask = Image.new("L", (size, size), 0)
        ImageDraw.Draw(mask).ellipse((0, 0, size - 1, size - 1), fill=255)
        round_icon.paste(square, (0, 0), mask)
        round_icon.save(mipmap / "ic_launcher_round.png", optimize=True)

    # In-app hero avatar and README artwork (Android illustration).
    avatar = flatten(center_square(android).resize((512, 512), Image.Resampling.LANCZOS))
    ANDROID_AVATAR.parent.mkdir(parents=True, exist_ok=True)
    avatar.save(ANDROID_AVATAR, "JPEG", quality=92, optimize=True)
    DOCS_AVATAR.parent.mkdir(parents=True, exist_ok=True)
    avatar.save(DOCS_AVATAR, "JPEG", quality=92, optimize=True)

    # iOS app icon: 1024 x 1024, opaque RGB, no rounded corners baked in.
    app_icon = flatten(center_square(apple).resize((1024, 1024), Image.Resampling.LANCZOS))
    IOS_APPICON.parent.mkdir(parents=True, exist_ok=True)
    app_icon.save(IOS_APPICON, "PNG", optimize=True)

    # In-app hero avatar for the iOS app (Apple illustration).
    ios_avatar = flatten(center_square(apple).resize((512, 512), Image.Resampling.LANCZOS))
    IOS_AVATAR.parent.mkdir(parents=True, exist_ok=True)
    ios_avatar.save(IOS_AVATAR, "JPEG", quality=92, optimize=True)


if __name__ == "__main__":
    main()
