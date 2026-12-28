#!/usr/bin/env python3
"""Macht aus dem Blender-Bild (build/aufsatz_<id>_roh.png) das Symbol fuer die Anzeige: beschnitten, mit hellem Rand wie ein Aufkleber.  python3 tools/aufsatzbild.py brause"""
import os, sys
from PIL import Image, ImageChops, ImageEnhance, ImageFilter
os.chdir(os.path.dirname(os.path.abspath(__file__)) + "/..")
for n in sys.argv[1:]:
    im = Image.open(f"build/aufsatz_{n}_roh.png").convert("RGBA"); im = im.crop(im.getbbox()); k = 430 / max(im.size); im = im.resize([round(v * k) for v in im.size], Image.LANCZOS)
    b = Image.new("RGBA", (512, 512)); b.paste(im, ((512 - im.width) // 2, (512 - im.height) // 2)); a = b.getchannel("A"); rand = a.filter(ImageFilter.GaussianBlur(7)).point(lambda v: min(255, max(0, (v - 14) * 9)))
    rgb = ImageEnhance.Color(b.convert("RGB")).enhance(1.7).convert("RGBA"); rgb.putalpha(a); o = Image.new("RGBA", b.size, (237, 227, 201, 0)); o.putalpha(rand); o.alpha_composite(rgb); o.resize((192, 192), Image.LANCZOS).save(f"assets/ui/aufsatz_{n}.png")
