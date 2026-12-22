"""Vẽ biểu tượng app dạng pixel art 8-bit (lưới 32x32) và xuất ra assets/icon.

Chạy:  python tool/make_icon.py
Rồi:   dart run flutter_launcher_icons

Không cần thư viện ngoài (PNG ghi bằng zlib). Xuất:
  icon.png             1024, cả cảnh (iOS, web, màn hình chào, Giới thiệu)
  icon_background.png  1024, cảnh + xe cho adaptive icon Android
  icon_foreground.png  1024, ghim đỏ trên nền trong suốt, nằm trong vùng an toàn
                       (cũng dùng làm icon đơn sắc)
  icon.svg, icon_foreground.svg  bản vector (mỗi dãy pixel cùng màu là một <rect>)
"""

import math
import os
import struct
import sys
import zlib

sys.stdout.reconfigure(encoding="utf-8")

N = 32  # lưới chính
OUT = os.path.join(os.path.dirname(__file__), "..", "assets", "icon")

PAL = {
    "K": (26, 28, 58),      # viền tối
    "a": (30, 108, 224),    # trời trên
    "b": (54, 140, 240),    # trời giữa
    "c": (110, 190, 250),   # trời gần chân trời
    "w": (255, 255, 255),
    "d": (196, 226, 252),   # bóng mây
    "e": (44, 84, 200),     # nhà xa
    "E": (30, 60, 160),     # nhà xa, bóng
    "i": (255, 236, 140),   # cửa sổ sáng đèn
    "g": (46, 170, 60),     # cỏ
    "G": (120, 214, 70),    # cỏ sáng
    "t": (34, 130, 50),     # bụi cây tối
    "T": (160, 228, 70),    # bụi cây sáng
    "u": (250, 222, 140),   # mặt đường
    "U": (222, 168, 70),    # mép đường
    "p": (232, 50, 46),     # đỏ (ghim, xe)
    "P": (176, 30, 38),     # đỏ, bóng
    "H": (255, 140, 110),   # đỏ, sáng
    "q": (246, 190, 150),   # nóc xe
    "o": (190, 244, 90),    # quầng sáng dưới ghim
    "y": (255, 196, 40),    # vàng (xu, tia sáng)
    "Y": (214, 130, 20),    # vàng, bóng
    "n": (34, 52, 130),     # kính xe
}

PIN = [
    "....KKKKK....",
    "..KKHHpppKK..",
    ".KHHpppppppK.",
    ".KHppKKKppPK.",
    "KHppKwwwKppPK",
    "KHpKwwwwwKpPK",
    "KppKwwwwwKpPK",
    "KppKwwwwwKpPK",
    "KpppKwwwKppPK",
    ".KpppKKKppPK.",
    ".KppppppppPK.",
    "..KpppppppK..",
    "..KppppppPK..",
    "...KpppppK...",
    "....KppPK....",
    ".....KpK.....",
    "......K......",
]
PIN_X, PIN_Y = 9, 2  # mũi ghim ở (15, 18)

CAR = [
    "...KKKKKK...",
    "..KqqqqqqK..",
    ".KnnnKnnnnK.",
    "KppppppppppK",
    "KpyppppppwpK",
    "KPPPPPPPPPPK",
    ".KK......KK.",
]
CAR_X, CAR_Y = 5, 20


def blank(fill=None):
    return [[fill] * N for _ in range(N)]


def stamp(grid, rows, x0, y0):
    for dy, row in enumerate(rows):
        for dx, ch in enumerate(row):
            if ch != "." and 0 <= y0 + dy < len(grid) and 0 <= x0 + dx < len(grid):
                grid[y0 + dy][x0 + dx] = ch


ROAD = ((1.0, 34.0), (16.0, 23.0), (32.0, 27.0), (15.5, 19.2))


def point(t):
    u = 1 - t
    p0, p1, p2, p3 = ROAD
    return tuple(u**3 * p0[i] + 3 * u * u * t * p1[i] + 3 * u * t * t * p2[i] + t**3 * p3[i] for i in (0, 1))


def bezier(p0, p1, p2, p3, steps=240):
    for i in range(steps + 1):
        t = i / steps
        u = 1 - t
        yield (
            u**3 * p0[0] + 3 * u * u * t * p1[0] + 3 * u * t * t * p2[0] + t**3 * p3[0],
            u**3 * p0[1] + 3 * u * u * t * p1[1] + 3 * u * t * t * p2[1] + t**3 * p3[1],
            t,
        )


# ---------------------------------------------------------------- cảnh nền
def scene():
    g = blank()
    for y in range(N):
        for x in range(N):
            g[y][x] = "a" if y < 6 else "b" if y < 11 else "c"

    stamp(g, ["..KKK....", ".KwwwKK..", "KwwwwwwK.", "KddddddK.", ".KKKKKK.."], 0, 5)
    stamp(g, ["..KKK..", ".KwwwK.", "KwwwwwK", "KdddddK", ".KKKKK."], 25, 8)

    for sx, sy in [(4, 2), (27, 4), (29, 22)]:  # sao lấp lánh
        stamp(g, [".w.", "www", ".w."], sx - 1, sy - 1)
    stamp(g, ["..y", ".y.", "..."], 24, 1)  # tia sáng cạnh ghim
    stamp(g, ["yy.", "..y", "..."], 25, 4)

    for x0, w, top in [(1, 3, 12), (4, 2, 15), (6, 3, 13), (22, 2, 15), (24, 3, 12), (27, 2, 14), (29, 3, 13)]:
        for y in range(top, 19):
            for x in range(x0, min(x0 + w, N)):
                g[y][x] = "E" if x == x0 + w - 1 else "e"
        if w >= 3:
            for y in range(top + 1, 18, 2):
                g[y][x0 + 1] = "i"

    for x in range(N):  # đồi cỏ
        h = 18 + round(1.3 * math.sin(x / 3.6 + 0.6))
        for y in range(h, N):
            g[y][x] = "G" if y < h + 2 else "g"

    # đường cong từ góc dưới trái lên mũi ghim, thu hẹp dần về xa
    road = set()
    pts = list(bezier(*ROAD))
    for y in range(N):
        for x in range(N):
            for px, py, t in pts:
                rad = 3.8 - 2.5 * t
                if (x + 0.5 - px) ** 2 + (y + 0.5 - py) ** 2 <= rad * rad:
                    road.add((x, y))
                    break
    for x, y in road:
        edge = any((x + dx, y + dy) not in road and 0 <= x + dx < N and 0 <= y + dy < N
                   for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1)))
        g[y][x] = "U" if edge else "u"

    for x, y in [(14, 19), (15, 19), (16, 19), (17, 19), (13, 19), (13, 20), (17, 20)]:
        if g[y][x] in "gG":
            g[y][x] = "o"

    stamp(g, ["..TT..", ".TTTt.", "TTTttt", "Tttttt"], 0, 16)
    stamp(g, ["..TTT.", ".TTTTt", "TTTttt"], 26, 17)
    stamp(g, ["....TT", "..TTTt", ".TTTtt", "TTTttt", "Tttttt"], 26, 27)
    stamp(g, ["..TT..", ".TTTt.", "TTtttt"], 15, 29)

    for t in (0.42, 0.85):  # xu vàng giữa đường
        cx, cy = point(t)
        stamp(g, ["yy", "YY"], int(cx) - 1 + (cx % 1 > 0.5), int(cy) - 1 + (cy % 1 > 0.5))

    stamp(g, ["ww"], 1, 22)  # vệt gió sau xe
    stamp(g, ["www"], 0, 24)
    stamp(g, CAR, CAR_X, CAR_Y)
    return g


def pin_layer():
    g = blank()
    stamp(g, PIN, PIN_X, PIN_Y)
    return g


def merge(bottom, top):
    return [[t if t else b for b, t in zip(rb, rt)] for rb, rt in zip(bottom, top)]


# ---------------------------------------------------------------- xuất
def pad(grid, total, fill_edges):
    """Đặt lưới N x N vào giữa lưới total x total (tô mép nếu cần)."""
    off = (total - N) // 2
    out = [[None] * total for _ in range(total)]
    for y in range(total):
        for x in range(total):
            sx, sy = x - off, y - off
            if 0 <= sx < N and 0 <= sy < N:
                out[y][x] = grid[sy][sx]
            elif fill_edges:  # trời hoặc cỏ trơn, tránh kéo dài mây thành sọc
                out[y][x] = "a" if sy < 6 else "b" if sy < 11 else "c" if sy < 18 else "g"
    return out


def write_png(path, grid, size=1024):
    n = len(grid)
    raw = bytearray()
    for py in range(size):
        raw.append(0)
        row = grid[py * n // size]
        for px in range(size):
            ch = row[px * n // size]
            raw += bytes(PAL[ch]) + b"\xff" if ch else b"\x00\x00\x00\x00"

    def chunk(tag, data):
        c = tag + data
        return struct.pack(">I", len(data)) + c + struct.pack(">I", zlib.crc32(c) & 0xFFFFFFFF)

    png = b"\x89PNG\r\n\x1a\n"
    png += chunk(b"IHDR", struct.pack(">IIBBBBB", size, size, 8, 6, 0, 0, 0))
    png += chunk(b"IDAT", zlib.compress(bytes(raw), 9))
    png += chunk(b"IEND", b"")
    with open(path, "wb") as f:
        f.write(png)


def write_svg(path, grid):
    n = len(grid)
    parts = [
        f'<svg xmlns="http://www.w3.org/2000/svg" width="1024" height="1024" '
        f'viewBox="0 0 {n} {n}" shape-rendering="crispEdges">',
        "<!-- Sinh bởi tool/make_icon.py: sửa ở đó rồi chạy lại -->",
    ]
    for y, row in enumerate(grid):
        x = 0
        while x < n:
            ch = row[x]
            w = 1
            while x + w < n and row[x + w] == ch:
                w += 1
            if ch:
                r, g, b = PAL[ch]
                parts.append(f'<rect x="{x}" y="{y}" width="{w}" height="1" fill="#{r:02X}{g:02X}{b:02X}"/>')
            x += w
    parts.append("</svg>")
    with open(path, "w", encoding="utf-8", newline="\n") as f:
        f.write("\n".join(parts) + "\n")


def main():
    bg = scene()
    full = merge(bg, pin_layer())
    write_png(os.path.join(OUT, "icon.png"), full)
    write_svg(os.path.join(OUT, "icon.svg"), full)

    # Adaptive icon Android: lớp 108dp, phần giữa 72dp hiện ra, vùng an toàn là
    # hình tròn đường kính 66dp. Đặt lưới 32 vào giữa lưới 48 (32/48 = 72/108).
    write_png(os.path.join(OUT, "icon_background.png"), pad(bg, 48, True))
    fg = pad(pin_layer(), 48, False)
    write_png(os.path.join(OUT, "icon_foreground.png"), fg)
    write_svg(os.path.join(OUT, "icon_foreground.svg"), fg)

    safe = 66 / 108 * 48 / 2
    worst = max(math.hypot(x + 0.5 - 24, y + 0.5 - 24)
                for y, row in enumerate(fg) for x, ch in enumerate(row) if ch)
    car = max(math.hypot(CAR_X + dx + 0.5 - 16, CAR_Y + dy + 0.5 - 16)
              for dy, row in enumerate(CAR) for dx, ch in enumerate(row) if ch != ".")
    print(f"ghim xa tâm nhất {worst:.1f} ô (an toàn {safe:.1f}); xe xa tâm nhất {car:.1f} ô (mặt nạ tròn 16)")


if __name__ == "__main__":
    main()
