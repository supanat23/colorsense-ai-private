"""ColorSense AI - ตรวจ Contrast Ratio ตาม WCAG 2.2 AA สำหรับ 10 ธีม + ธีมทดลองไล่สี 10 ชุด (gradient_<profile>_<light|dark>)
และจำลองภาวะตาบอดสี (Machado 2009) ตรวจว่าสีหลักของธีมทดลองยังแยกกันได้ในโปรไฟล์ของมันเอง
รัน: python3 contrast_check.py
ผลลัพธ์: theme_tokens.json, contrast_report.md, contrast_report.csv (อยู่โฟลเดอร์เดียวกับสคริปต์)
"""
import csv, json, math, os, sys

TOKENS = ["primary","secondary","accent","background","surface","surfaceVariant",
          "textPrimary","textSecondary","button","buttonText","border","focus",
          "success","warning","error","disabled"]

THEMES = {
 "normal_light": dict(primary="#1F5FA8", secondary="#00695C", accent="#7B3FA0",
   background="#F6F6F3", surface="#FFFFFF", surfaceVariant="#E9ECEF",
   textPrimary="#1B1E22", textSecondary="#474D55", button="#1F5FA8", buttonText="#FFFFFF",
   border="#737A83", focus="#A04A00", success="#1B6E30", warning="#7F5200", error="#B3261E", disabled="#8A9097"),
 "normal_dark": dict(primary="#8AB8F0", secondary="#5FC7B6", accent="#CFA6EC",
   background="#121417", surface="#1B1E22", surfaceVariant="#272B30",
   textPrimary="#E6E8EB", textSecondary="#B3B9C0", button="#8AB8F0", buttonText="#0D1B2A",
   border="#7F8790", focus="#FFB870", success="#7FD49A", warning="#F2C14E", error="#FF8A80", disabled="#6B7179"),
 "protanopia_light": dict(primary="#0B5CAD", secondary="#5A4A00", accent="#8F4F00",
   background="#F6F6F3", surface="#FFFFFF", surfaceVariant="#E9ECEF",
   textPrimary="#1B1E22", textSecondary="#474D55", button="#0B5CAD", buttonText="#FFFFFF",
   border="#737A83", focus="#8F4F00", success="#0B5CAD", warning="#6E5A00", error="#7A1F1F", disabled="#8A9097"),
 "protanopia_dark": dict(primary="#7DB7F5", secondary="#E8CF6A", accent="#FFB45E",
   background="#121417", surface="#1B1E22", surfaceVariant="#272B30",
   textPrimary="#E6E8EB", textSecondary="#B3B9C0", button="#7DB7F5", buttonText="#0D1B2A",
   border="#7F8790", focus="#FFB45E", success="#7DB7F5", warning="#E8CF6A", error="#FF7A85", disabled="#6B7179"),
 "deuteranopia_light": dict(primary="#1A56A6", secondary="#5A4A00", accent="#9C4A00",
   background="#F6F6F3", surface="#FFFFFF", surfaceVariant="#E9ECEF",
   textPrimary="#1B1E22", textSecondary="#474D55", button="#1A56A6", buttonText="#FFFFFF",
   border="#737A83", focus="#9C4A00", success="#1A56A6", warning="#6E5A00", error="#7A1F1F", disabled="#8A9097"),
 "deuteranopia_dark": dict(primary="#86BCF7", secondary="#E8CF6A", accent="#FFAA5C",
   background="#121417", surface="#1B1E22", surfaceVariant="#272B30",
   textPrimary="#E6E8EB", textSecondary="#B3B9C0", button="#86BCF7", buttonText="#0D1B2A",
   border="#7F8790", focus="#FFAA5C", success="#86BCF7", warning="#E8CF6A", error="#FF7A85", disabled="#6B7179"),
 "tritanopia_light": dict(primary="#A3214F", secondary="#00666B", accent="#B0174F",
   background="#F6F6F3", surface="#FFFFFF", surfaceVariant="#E9ECEF",
   textPrimary="#1B1E22", textSecondary="#474D55", button="#A3214F", buttonText="#FFFFFF",
   border="#737A83", focus="#00666B", success="#00666B", warning="#5C5C5C", error="#B0174F", disabled="#8A9097"),
 "tritanopia_dark": dict(primary="#FF8FB3", secondary="#5CD0D6", accent="#FF8FB3",
   background="#121417", surface="#1B1E22", surfaceVariant="#272B30",
   textPrimary="#E6E8EB", textSecondary="#B3B9C0", button="#FF8FB3", buttonText="#2A0A16",
   border="#7F8790", focus="#5CD0D6", success="#5CD0D6", warning="#D9D9D9", error="#FF8FB3", disabled="#6B7179"),
 "monochromacy_light": dict(primary="#262626", secondary="#4D4D4D", accent="#000000",
   background="#F5F5F5", surface="#FFFFFF", surfaceVariant="#E6E6E6",
   textPrimary="#1A1A1A", textSecondary="#4A4A4A", button="#262626", buttonText="#FFFFFF",
   border="#767676", focus="#000000", success="#333333", warning="#4D4D4D", error="#1A1A1A", disabled="#8C8C8C"),
 "monochromacy_dark": dict(primary="#E0E0E0", secondary="#BDBDBD", accent="#FFFFFF",
   background="#121212", surface="#1C1C1C", surfaceVariant="#2A2A2A",
   textPrimary="#E8E8E8", textSecondary="#B5B5B5", button="#E0E0E0", buttonText="#121212",
   border="#808080", focus="#FFFFFF", success="#E0E0E0", warning="#C2C2C2", error="#FFFFFF", disabled="#6E6E6E"),
 # ธีมทดลองไล่สี: สร้างจาก GRADIENT_BASE ด้านล่าง (5 โปรไฟล์ x สว่าง/มืด) เพิ่มเข้า THEMES ใน build_gradient_themes()
}

# ธีมทดลองไล่สี (เปิดด้วยสวิตช์ในตั้งค่า) ชุดละ 1 โปรไฟล์ x 1 ความสว่าง ตามโหมดสว่าง/มืดที่ผู้ใช้เลือก
# แต่ละชุดมี 13 token (ไม่รวมสีสถานะ) + สีไล่ สีสถานะ success/warning/error คัดลอกจาก <profile>_<light|dark>
# เพื่อให้ความหมายของสถานะเหมือนธีมเดิมของโปรไฟล์นั้น
#   accent (gradientStart/Middle/End): ไล่สีสำหรับกราฟิกที่ไม่มีข้อความทับ (วงแหวน แท่งกราฟ ขอบปุ่มรอง แถบสไลเดอร์ Orb)
#   button (buttonGradient*): ไล่สีสำหรับพื้นที่มีข้อความ onGradient ทับ (ปุ่มหลัก แท็บที่เลือก)
# แนวสีหลักต่อโปรไฟล์
#   normal        น้ำเงิน-ม่วง-ชมพู (ค่าเดิมของธีมทดลอง)
#   protan/deutan น้ำเงิน-เหลือง-ส้ม (เลี่ยงแดง/เขียว และม่วง/น้ำเงิน)
#   tritan        ฟ้าอมเขียว-ชมพูกุหลาบ-แดง (เลี่ยงน้ำเงิน/เขียว และเหลือง/ชมพูอ่อน)
#   monochromacy  ไล่ความสว่างอย่างเดียว (โหมดมืด: ปุ่มสว่าง ตัวอักษรเข้ม)
GRADIENT_BASE = {
 "gradient_normal_dark": (dict(primary="#A5B4FF", secondary="#E9A8F7", accent="#8B5CF6",
   background="#15151B", surface="#22222B", surfaceVariant="#2C2C37",
   textPrimary="#F4F2FA", textSecondary="#C9C9D6", button="#7B4CF0", buttonText="#FFFFFF",
   border="#80809A", focus="#F0ABFC", disabled="#73738A"),
   dict(gradientStart="#536DFE", gradientMiddle="#8B5CF6", gradientEnd="#D946EF",
   buttonGradientStart="#3D5AFE", buttonGradientMiddle="#7B4CF0", buttonGradientEnd="#B23ACB",
   onGradient="#FFFFFF", shadow="#000000")),
 "gradient_normal_light": (dict(primary="#3346D3", secondary="#9C2496", accent="#7C3AED",
   background="#F6F4FB", surface="#FFFFFF", surfaceVariant="#ECE8F6",
   textPrimary="#1B1A22", textSecondary="#4A4858", button="#6D3FE0", buttonText="#FFFFFF",
   border="#767490", focus="#B0127A", disabled="#8E8CA0"),
   dict(gradientStart="#3D5AFE", gradientMiddle="#7C3AED", gradientEnd="#C026D3",
   buttonGradientStart="#3D5AFE", buttonGradientMiddle="#6D3FE0", buttonGradientEnd="#A21CAF",
   onGradient="#FFFFFF", shadow="#4B3D8F")),
 "gradient_protanopia_dark": (dict(primary="#7DB7F5", secondary="#E8CF6A", accent="#FFB45E",
   background="#13161C", surface="#1E222B", surfaceVariant="#292E39",
   textPrimary="#F2F4F8", textSecondary="#C3C8D2", button="#E8CF6A", buttonText="#10151F",
   border="#80879A", focus="#FFFFFF", disabled="#6B7180"),
   dict(gradientStart="#5AA0F2", gradientMiddle="#F2DC7A", gradientEnd="#F08A24",
   buttonGradientStart="#7DB7F5", buttonGradientMiddle="#E8CF6A", buttonGradientEnd="#FFB45E",
   onGradient="#10151F", shadow="#000000")),
 "gradient_protanopia_light": (dict(primary="#0B5CAD", secondary="#5A4A00", accent="#8F4F00",
   background="#F5F6F9", surface="#FFFFFF", surfaceVariant="#E7EBF1",
   textPrimary="#1A1D23", textSecondary="#464C57", button="#6E5600", buttonText="#FFFFFF",
   border="#737A86", focus="#0B5CAD", disabled="#8A909B"),
   dict(gradientStart="#1565C0", gradientMiddle="#8F7600", gradientEnd="#A84300",
   buttonGradientStart="#0B5CAD", buttonGradientMiddle="#6E5600", buttonGradientEnd="#A04B00",
   onGradient="#FFFFFF", shadow="#30405A")),
 "gradient_deuteranopia_dark": (dict(primary="#86BCF7", secondary="#E8CF6A", accent="#FFAA5C",
   background="#14161B", surface="#1F222A", surfaceVariant="#2A2E38",
   textPrimary="#F2F4F8", textSecondary="#C3C8D2", button="#E8CF6A", buttonText="#10151F",
   border="#80879A", focus="#FFFFFF", disabled="#6B7180"),
   dict(gradientStart="#5C9EF0", gradientMiddle="#F2DC7A", gradientEnd="#F0861F",
   buttonGradientStart="#86BCF7", buttonGradientMiddle="#E8CF6A", buttonGradientEnd="#FFAA5C",
   onGradient="#10151F", shadow="#000000")),
 "gradient_deuteranopia_light": (dict(primary="#1A56A6", secondary="#5A4A00", accent="#9C4A00",
   background="#F5F6F9", surface="#FFFFFF", surfaceVariant="#E7EBF1",
   textPrimary="#1A1D23", textSecondary="#464C57", button="#6B5400", buttonText="#FFFFFF",
   border="#737A86", focus="#1A56A6", disabled="#8A909B"),
   dict(gradientStart="#1A5FC4", gradientMiddle="#957C00", gradientEnd="#8F3300",
   buttonGradientStart="#1A56A6", buttonGradientMiddle="#6B5400", buttonGradientEnd="#A34A00",
   onGradient="#FFFFFF", shadow="#30405A")),
 "gradient_tritanopia_dark": (dict(primary="#5CD0D6", secondary="#FF9FB4", accent="#FF7A7A",
   background="#17141A", surface="#231F27", surfaceVariant="#2E2A33",
   textPrimary="#F6F2F4", textSecondary="#CFC6CC", button="#FFA3B8", buttonText="#1A0A10",
   border="#8A8090", focus="#5CD0D6", disabled="#75707A"),
   dict(gradientStart="#3CCFD6", gradientMiddle="#F0A0B4", gradientEnd="#FF6B6B",
   buttonGradientStart="#5CD0D6", buttonGradientMiddle="#FFA3B8", buttonGradientEnd="#FF7A7A",
   onGradient="#1A0A10", shadow="#000000")),
 "gradient_tritanopia_light": (dict(primary="#00666B", secondary="#A3214F", accent="#B0174F",
   background="#F8F5F6", surface="#FFFFFF", surfaceVariant="#F0E8EB",
   textPrimary="#1E1A1C", textSecondary="#51474C", button="#7F3550", buttonText="#FFFFFF",
   border="#7D7378", focus="#00666B", disabled="#958C91"),
   dict(gradientStart="#00838A", gradientMiddle="#8C4A5E", gradientEnd="#C2185B",
   buttonGradientStart="#00666B", buttonGradientMiddle="#7F3550", buttonGradientEnd="#A3214F",
   onGradient="#FFFFFF", shadow="#4A2A36")),
 "gradient_monochromacy_dark": (dict(primary="#E0E0E0", secondary="#999999", accent="#FFFFFF",
   background="#121212", surface="#1C1C1C", surfaceVariant="#2A2A2A",
   textPrimary="#EDEDED", textSecondary="#B8B8B8", button="#D6D6D6", buttonText="#121212",
   border="#858585", focus="#FFFFFF", disabled="#6E6E6E"),
   dict(gradientStart="#FFFFFF", gradientMiddle="#C4C4C4", gradientEnd="#8A8A8A",
   buttonGradientStart="#F5F5F5", buttonGradientMiddle="#D6D6D6", buttonGradientEnd="#A8A8A8",
   onGradient="#121212", shadow="#000000")),
 "gradient_monochromacy_light": (dict(primary="#1F1F1F", secondary="#5E5E5E", accent="#000000",
   background="#F5F5F5", surface="#FFFFFF", surfaceVariant="#E8E8E8",
   textPrimary="#141414", textSecondary="#474747", button="#333333", buttonText="#FFFFFF",
   border="#767676", focus="#000000", disabled="#8C8C8C"),
   dict(gradientStart="#000000", gradientMiddle="#3A3A3A", gradientEnd="#6B6B6B",
   buttonGradientStart="#1A1A1A", buttonGradientMiddle="#333333", buttonGradientEnd="#555555",
   onGradient="#FFFFFF", shadow="#404040")),
}

GRADIENTS = {}
def build_gradient_themes():
    """เติมสีสถานะจากธีมเดิมของโปรไฟล์ แล้วเพิ่มธีมทดลองเข้า THEMES/GRADIENTS"""
    for name, (base, grad) in GRADIENT_BASE.items():
        _, profile, bright = name.split("_")
        src = THEMES[f"{profile}_{bright}"]
        THEMES[name] = {**base, **{k: src[k] for k in ("success", "warning", "error")}}
        GRADIENTS[name] = grad
build_gradient_themes()

GRADIENT_SAMPLES = 8   # จำนวนจุดที่สุ่มตรวจระหว่าง stop สองตัว (รวมจุดกลางทางของ gradient)

# (foreground, background, minimum, type)
CHECKS = [
 ("textPrimary","background",4.5,"ข้อความ"), ("textPrimary","surface",4.5,"ข้อความ"),
 ("textPrimary","surfaceVariant",4.5,"ข้อความ"), ("textSecondary","background",4.5,"ข้อความ"),
 ("textSecondary","surface",4.5,"ข้อความ"), ("textSecondary","surfaceVariant",4.5,"ข้อความ"),
 ("primary","background",4.5,"ข้อความ/ลิงก์"), ("primary","surface",4.5,"ข้อความ/ลิงก์"),
 ("secondary","background",4.5,"ข้อความ"), ("secondary","surface",4.5,"ข้อความ"),
 ("buttonText","button",4.5,"ข้อความบนปุ่ม"),
 ("button","background",3.0,"UI: ปุ่มกับพื้นหลัง"), ("button","surface",3.0,"UI: ปุ่มกับการ์ด"),
 ("accent","background",3.0,"UI: CS Orb/ไฮไลต์"), ("accent","surface",3.0,"UI: CS Orb/ไฮไลต์"),
 ("border","background",3.0,"UI: เส้นขอบ"), ("border","surface",3.0,"UI: เส้นขอบ"),
 ("focus","background",3.0,"UI: Focus ring"), ("focus","surface",3.0,"UI: Focus ring"),
 ("success","background",4.5,"ข้อความสถานะ"), ("success","surface",4.5,"ข้อความสถานะ"),
 ("warning","background",4.5,"ข้อความสถานะ"), ("warning","surface",4.5,"ข้อความสถานะ"),
 ("error","background",4.5,"ข้อความสถานะ"), ("error","surface",4.5,"ข้อความสถานะ"),
 ("disabled","surface",3.0,"Disabled (WCAG ยกเว้น, ตั้งเป้าเอง)"),
]

def rgb(h):
    h = h.lstrip("#"); return tuple(int(h[i:i+2],16) for i in (0,2,4))

def _lin(c):
    c /= 255.0
    return c/12.92 if c <= 0.04045 else ((c+0.055)/1.055)**2.4   # WCAG 2.x (sRGB)

def luminance(h):
    r,g,b = (_lin(c) for c in rgb(h))
    return 0.2126*r + 0.7152*g + 0.0722*b

def contrast(a, b):
    la, lb = luminance(a), luminance(b)
    hi, lo = max(la,lb), min(la,lb)
    return (hi+0.05)/(lo+0.05)

# --- จำลองภาวะตาบอดสี (Machado et al. 2009, severity 1.0) ใช้ตรวจว่าสีสถานะยังแยกกันได้ ---
SIM = {
 "protan": [[0.152286,1.052583,-0.204868],[0.114503,0.786281,0.099216],[-0.003882,-0.048116,1.051998]],
 "deutan": [[0.367322,0.860646,-0.227968],[0.280085,0.672501,0.047413],[-0.011820,0.042940,0.968881]],
 "tritan": [[1.255528,-0.076749,-0.178779],[-0.078411,0.930809,0.147602],[0.004733,0.691367,0.303900]],
}
def _enc(c):
    c = min(1,max(0,c)); return 12.92*c if c <= 0.0031308 else 1.055*c**(1/2.4)-0.055
def simulate(h, kind):
    lin = [_lin(c) for c in rgb(h)]
    if kind == "achroma":
        y = 0.2126*lin[0]+0.7152*lin[1]+0.0722*lin[2]; out = [y,y,y]
    else:
        m = SIM[kind]; out = [sum(m[i][j]*lin[j] for j in range(3)) for i in range(3)]
    return "#%02X%02X%02X" % tuple(round(_enc(c)*255) for c in out)
def lab(h):
    r,g,b = (_lin(c) for c in rgb(h))
    x = (0.4124*r+0.3576*g+0.1805*b)/0.95047; y = 0.2126*r+0.7152*g+0.0722*b; z = (0.0193*r+0.1192*g+0.9505*b)/1.08883
    f = lambda t: t**(1/3) if t > 0.008856 else 7.787*t+16/116
    return (116*f(y)-16, 500*(f(x)-f(y)), 200*(f(y)-f(z)))
def delta_e(a,b):
    return math.dist(lab(a), lab(b))   # CIE76

PROFILE_SIM = {"gradient":None,"normal":None,"protanopia":"protan","deuteranopia":"deutan","tritanopia":"tritan","monochromacy":"achroma"}

def lerp_hex(a, b, t):
    """ผสมสีแบบเดียวกับ Color.lerp ของ Flutter (เชิงเส้นในช่อง sRGB)"""
    ra, rb = rgb(a), rgb(b)
    return "#%02X%02X%02X" % tuple(round(x + (y - x) * t) for x, y in zip(ra, rb))

def gradient_points(stops):
    """stop ทุกตัว + จุดระหว่าง stop ที่ติดกัน"""
    pts = []
    for a, b in zip(stops, stops[1:]):
        pts += [lerp_hex(a, b, i / GRADIENT_SAMPLES) for i in range(GRADIENT_SAMPLES)]
    return pts + [stops[-1]]

def gradient_rows(name, t, g):
    """คู่สีของสีไล่: ข้อความบนปุ่มไล่สีทุกจุด, ปุ่ม/กราฟิกกับพื้นหลังและการ์ด"""
    out = []
    def add(label, fg, bg, need, kind):
        r = contrast(fg, bg)
        out.append(dict(theme=name, token=label, fg=fg, bg=bg, ratio=f"{r:.2f}",
                        need=f"{need}:1", kind=kind, result="Pass" if r >= need else "FAIL"))
    button = [g["buttonGradientStart"], g["buttonGradientMiddle"], g["buttonGradientEnd"]]
    accent = [g["gradientStart"], g["gradientMiddle"], g["gradientEnd"]]
    # ข้อความบนปุ่ม: ใช้จุดที่แย่ที่สุดของ gradient (รวมจุดกลางทาง)
    worst = min(gradient_points(button), key=lambda c: contrast(g["onGradient"], c))
    add("onGradient / buttonGradient (จุดแย่สุด)", g["onGradient"], worst, 4.5, "ข้อความบนปุ่มไล่สี")
    for k in ("buttonGradientStart", "buttonGradientMiddle", "buttonGradientEnd"):
        add(f"onGradient / {k}", g["onGradient"], g[k], 4.5, "ข้อความบนปุ่มไล่สี")
    # ชิปที่เลือก/ป้ายค่าสไลเดอร์: พื้น button ทึบ ตัวอักษร onGradient
    add("onGradient / button", g["onGradient"], t["button"], 4.5, "ข้อความบนชิป/ป้ายค่า")
    for bg in ("background", "surface"):
        worst = min(gradient_points(button), key=lambda c: contrast(c, t[bg]))
        add(f"buttonGradient (จุดแย่สุด) / {bg}", worst, t[bg], 3.0, "UI: ปุ่มไล่สีกับพื้น")
        worst = min(gradient_points(accent), key=lambda c: contrast(c, t[bg]))
        add(f"gradient (จุดแย่สุด) / {bg}", worst, t[bg], 3.0, "UI: กราฟิกไล่สี/ขอบ")
    # แถบสไลเดอร์/กราฟที่เลือกแล้ว กับส่วนที่ยังไม่เลือก (surfaceVariant)
    worst = min(gradient_points(accent), key=lambda c: contrast(c, t["surfaceVariant"]))
    add("gradient (จุดแย่สุด) / surfaceVariant", worst, t["surfaceVariant"], 3.0, "UI: แถบสไลเดอร์/กราฟ")
    # ไอคอนสีพื้นหลังบน Orb ไล่สี
    worst = min(gradient_points(accent), key=lambda c: contrast(t["background"], c))
    add("background / gradient (จุดแย่สุด)", t["background"], worst, 3.0, "UI: ไอคอนบน CS Orb")
    # ปุ่มหมุนของสวิตช์/สไลเดอร์ (onGradient) บนแถบสีเน้น
    add("onGradient / accent", g["onGradient"], t["accent"], 3.0, "UI: ปุ่มสวิตช์บนแถบที่เปิด")
    worst = min(gradient_points(accent), key=lambda c: contrast(g["onGradient"], c))
    add("onGradient / gradient (จุดแย่สุด)", g["onGradient"], worst, 3.0, "UI: ปุ่มสไลเดอร์บนแถบไล่สี")
    # สีสถานะบน surfaceVariant (แผง/แบนเนอร์)
    for k in ("success", "warning", "error"):
        add(f"{k} / surfaceVariant", t[k], t["surfaceVariant"], 4.5, "ข้อความสถานะ")
    return out

# --- ตรวจว่าสีหลักของธีมทดลองยังแยกกันได้ หลังจำลองตามโปรไฟล์ของธีมนั้น ---
# (ชื่อคู่, key a, key b, ΔE ขั้นต่ำ) ΔE = CIE76 ของสีที่จำลองแล้ว
SEPARATION = [
 ("ต้น vs ปลายสีไล่", "gradientStart", "gradientEnd", 30),
 ("ต้น vs กลางสีไล่", "gradientStart", "gradientMiddle", 15),
 ("กลาง vs ปลายสีไล่", "gradientMiddle", "gradientEnd", 15),
 ("ต้น vs ปลายปุ่มไล่สี", "buttonGradientStart", "buttonGradientEnd", 25),
 ("primary vs secondary", "primary", "secondary", 25),
 ("ปุ่ม vs การ์ด", "button", "surface", 30),
 ("สีเน้น vs แถบที่ยังไม่เลือก", "accent", "surfaceVariant", 30),
]

def sim_kind(name):
    """ชนิดการจำลองของธีม: gradient_<profile>_x หรือ <profile>_x"""
    parts = name.split("_")
    return PROFILE_SIM[parts[1] if parts[0] == "gradient" else parts[0]]

def separation_rows(name, t, g):
    kind = sim_kind(name)
    allc = {**t, **g}
    sim = lambda k: simulate(allc[k], kind) if kind else allc[k]
    rows = []
    for label, a, b, need in SEPARATION:
        d = delta_e(sim(a), sim(b))
        rows.append(dict(theme=name, sim=kind or "ไม่จำลอง", pair=f"{label} ({a} / {b})",
                         a=sim(a), b=sim(b), de=d, need=need, ok=d >= need))
    return rows

def old_palette_rows():
    """เทียบ: สีไล่น้ำเงิน-ม่วง-ชมพูเดิม เมื่อผู้ใช้แต่ละโปรไฟล์มอง (เหตุผลที่ต้องแยกพาเลตต์)"""
    g = GRADIENTS["gradient_normal_dark"]
    out = []
    for kind in ("protan", "deutan", "tritan", "achroma"):
        a, m, b = (simulate(g[k], kind) for k in ("gradientStart", "gradientMiddle", "gradientEnd"))
        out.append(f"| น้ำเงิน-ม่วง-ชมพูเดิม | {kind} | {delta_e(a,b):.1f} | {delta_e(a,m):.1f} | {delta_e(m,b):.1f} |")
    return out

def main():
    out = os.path.dirname(os.path.abspath(__file__))
    rows, fails = [], 0
    for name, t in THEMES.items():
        assert set(t) == set(TOKENS), name
        for fg, bg, need, kind in CHECKS:
            r = contrast(t[fg], t[bg]); ok = r >= need
            fails += (not ok)
            rows.append(dict(theme=name, token=f"{fg} / {bg}", fg=t[fg], bg=t[bg],
                             ratio=f"{r:.2f}", need=f"{need}:1", kind=kind, result="Pass" if ok else "FAIL"))
        if name in GRADIENTS:
            extra = gradient_rows(name, t, GRADIENTS[name])
            fails += sum(r["result"] == "FAIL" for r in extra)
            rows += extra
    sep = [r for n in GRADIENTS for r in separation_rows(n, THEMES[n], GRADIENTS[n])]
    sep_fails = sum(not r["ok"] for r in sep)
    with open(os.path.join(out,"contrast_report.csv"),"w",newline="",encoding="utf-8") as f:
        w = csv.DictWriter(f, fieldnames=rows[0].keys()); w.writeheader(); w.writerows(rows)
    tokens = {n:{k:{"hex":v,"rgb":list(rgb(v))} for k,v in {**t, **GRADIENTS.get(n, {})}.items()}
              for n,t in THEMES.items()}
    with open(os.path.join(out,"theme_tokens.json"),"w",encoding="utf-8") as f:
        json.dump(tokens, f, indent=2, ensure_ascii=False)
    md = ["| ธีม | คู่สี (fg / bg) | HEX fg | HEX bg | Contrast | เกณฑ์ | ประเภท | ผล |","|---|---|---|---|---|---|---|---|"]
    md += [f"| {r['theme']} | {r['token']} | `{r['fg']}` | `{r['bg']}` | {r['ratio']}:1 | {r['need']} | {r['kind']} | {r['result']} |" for r in rows]
    # CVD distinguishability of status colours
    md2 = ["| ธีม | จำลองเป็น | Success vs Error ΔE | Success vs Warning ΔE | Warning vs Error ΔE |","|---|---|---|---|---|"]
    for name, t in THEMES.items():
        kind = sim_kind(name)
        sims = {k:(simulate(t[k],kind) if kind else t[k]) for k in ("success","warning","error")}
        d = lambda a,b: f"{delta_e(sims[a],sims[b]):.1f}"
        md2.append(f"| {name} | {kind or 'ไม่จำลอง'} | {d('success','error')} | {d('success','warning')} | {d('warning','error')} |")
    md3 = ["## สีหลักของธีมทดลองไล่สี หลังจำลองตามโปรไฟล์", "",
           "| ธีม | จำลองเป็น | คู่สี | หลังจำลอง a | หลังจำลอง b | ΔE | ขั้นต่ำ | ผล |","|---|---|---|---|---|---|---|---|"]
    md3 += [f"| {r['theme']} | {r['sim']} | {r['pair']} | `{r['a']}` | `{r['b']}` | {r['de']:.1f} | {r['need']} | {'Pass' if r['ok'] else 'FAIL'} |" for r in sep]
    md3 += ["", "เทียบ: สีไล่เดิมเมื่อจำลองแต่ละภาวะ (ΔE ต่ำ = ไล่สีแล้วดูเป็นสีเดียวกัน)", "",
            "| สีไล่ | จำลองเป็น | ต้น vs ปลาย ΔE | ต้น vs กลาง ΔE | กลาง vs ปลาย ΔE |", "|---|---|---|---|---|"]
    md3 += old_palette_rows()
    with open(os.path.join(out,"contrast_report.md"),"w",encoding="utf-8") as f:
        f.write("\n".join(md)+"\n\n"+"\n".join(md2)+"\n\n"+"\n".join(md3)+"\n")
    ratios = [float(r["ratio"]) for r in rows]
    print(f"checked {len(rows)} pairs, fails = {fails}, min ratio = {min(ratios):.2f}")
    print(f"separation checks {len(sep)}, fails = {sep_fails}")
    for r in rows:
        if r["result"] == "FAIL": print("FAIL", r["theme"], r["token"], r["fg"], r["bg"], r["ratio"], r["need"])
    for r in sep:
        if not r["ok"]: print("SEP FAIL", r["theme"], r["pair"], f"{r['de']:.1f}", r["need"])
    print("\n".join(md3[-7:]))
    sys.exit(1 if fails or sep_fails else 0)

if __name__ == "__main__":
    main()
