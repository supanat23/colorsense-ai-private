# -*- coding: utf-8 -*-
"""สร้าง assets/game/tailwind.css และ fonts.css ของโหมดเกม

โหมดเกมต้องเล่นได้โดยไม่ต่อเน็ต จึงใช้ Tailwind (MIT) ตอนสร้างไฟล์เท่านั้น:
เปิดหน้าเกมใน Chrome/Edge แบบไม่มีหน้าต่างพร้อม Tailwind Play CDN แล้วเก็บ CSS ที่ได้
รันเมื่อเพิ่มคลาสใหม่ใน assets/game/index.html (ต้องต่อเน็ต):

    python tools/build_game_css.py
"""
import base64
import html
import re
import subprocess
import tempfile
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
GAME = ROOT / 'assets' / 'game'
BROWSERS = [
    r'C:\Program Files\Google\Chrome\Application\chrome.exe',
    r'C:\Program Files (x86)\Microsoft\Edge\Application\msedge.exe',
]
CONFIG = """tailwind.config = { theme: { extend: {
  fontFamily: {
    sans: ['GameThai', 'system-ui', 'sans-serif'],
    body: ['GameThai', 'system-ui', 'sans-serif'],
    mono: ['GameThai', 'ui-monospace', 'monospace'],
  },
  colors: { studio: '#141923', surface: '#1D2432', surfaceLight: '#273144', borderDark: '#334155' },
} } };"""


def main():
    page = (GAME / 'index.html').read_text(encoding='utf-8')
    # ทุกคลาส รวมที่อยู่ในสคริปต์ ต้องอยู่ใน DOM ให้ Tailwind เห็น
    words = sorted(set(re.findall(r'[A-Za-z0-9!\-\[\]_./:%#(),]+', page)))
    probe = (
        '<!DOCTYPE html><meta charset="utf-8">'
        '<script src="https://cdn.tailwindcss.com"></script>'
        f'<script>{CONFIG}</script>'
        f'<div class="{html.escape(" ".join(words))}"></div>'
    )
    browser = next(b for b in BROWSERS if Path(b).exists())
    with tempfile.TemporaryDirectory(ignore_cleanup_errors=True) as tmp:
        src = Path(tmp) / 'probe.html'
        src.write_text(probe, encoding='utf-8')
        dom = subprocess.run(
            [browser, '--headless=new', '--disable-gpu', '--virtual-time-budget=20000',
             f'--user-data-dir={tmp}/profile', '--dump-dom', src.as_uri()],
            capture_output=True, timeout=120, check=True,
        ).stdout.decode('utf-8')
    styles = [s for s in re.findall(r'<style[^>]*>(.*?)</style>', dom, re.S) if '--tw-' in s]
    if len(styles) != 1:
        raise SystemExit('ไม่พบ CSS จาก Tailwind (ต่อเน็ตอยู่หรือไม่)')
    css = html.unescape(styles[0]).strip() + '\n'
    (GAME / 'tailwind.css').write_text(css, encoding='utf-8', newline='\n')

    faces = []
    for name, weight in (('Regular', '400 500'), ('Bold', '600 700')):
        data = base64.b64encode((ROOT / f'assets/fonts/NotoSansThai-{name}.ttf').read_bytes()).decode()
        faces.append(
            f"@font-face{{font-family:'GameThai';font-weight:{weight};"
            f"src:url(data:font/ttf;base64,{data}) format('truetype');"
            'unicode-range:U+0E00-0E7F,U+200C-200D,U+25CC}'
        )
    (GAME / 'fonts.css').write_text(
        '/* Noto Sans Thai, SIL OFL 1.1 (assets/fonts/OFL-NotoSansThai.txt) */\n' + '\n'.join(faces) + '\n',
        encoding='utf-8', newline='\n')
    print('tailwind.css', len(css))


if __name__ == '__main__':
    main()
