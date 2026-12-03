#!/usr/bin/env python3
"""把 ~/.face 裁成圆形（抗锯齿、四角透明），输出给 fastfetch 当 logo 用。

用法：
    ~/.config/fastfetch/avatar-circle.py            # 读 ~/.face，写 avatar.png
    ~/.config/fastfetch/avatar-circle.py 图.png     # 指定源图
"""

import os
import sys

from PIL import Image, ImageDraw

SRC = os.path.expanduser(sys.argv[1] if len(sys.argv) > 1 else "~/.face")
OUT = os.path.join(os.path.dirname(os.path.realpath(__file__)), "avatar.png")
SIZE = 512          # 输出像素尺寸
SUPERSAMPLE = 4     # 画遮罩时的放大倍数，用来抗锯齿


def main():
    img = Image.open(SRC).convert("RGBA")
    side = min(img.size)
    left = (img.width - side) // 2
    top = (img.height - side) // 2
    img = img.crop((left, top, left + side, top + side))

    big = SIZE * SUPERSAMPLE
    mask = Image.new("L", (big, big), 0)
    ImageDraw.Draw(mask).ellipse((0, 0, big - 1, big - 1), fill=255)
    mask = mask.resize((SIZE, SIZE), Image.LANCZOS)

    img = img.resize((SIZE, SIZE), Image.LANCZOS)
    img.putalpha(mask)
    img.save(OUT)
    print(f"{SRC} -> {OUT} ({SIZE}x{SIZE}, 圆形)")


if __name__ == "__main__":
    main()
