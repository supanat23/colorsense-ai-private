"""ColorSense AI - ตรวจ Contrast Ratio ตาม WCAG 2.2 AA สำหรับ 10 ธีม + ธีมทดลองไล่สี (gradient_dark)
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
 # ธีมทดลองไล่สีเข้ม (เปิดด้วยสวิตช์ในตั้งค่า) ใช้โหมดมืดเสมอ
 # success/warning/error ในแอปจะใช้ของ <profile>_dark แทน (ตรวจแยกใน GRADIENT_STATUS ด้านล่าง)
 "gradient_dark": dict(primary="#A5B4FF", secondary="#E9A8F7", accent="#8B5CF6",
   background="#15151B", surface="#22222B", surfaceVariant="#2C2C37",
   textPrimary="#F4F2FA", textSecondary="#C9C9D6", button="#7B4CF0", buttonText="#FFFFFF",
   border="#80809A", focus="#F0ABFC", success="#7FD49A", warning="#F2C14E", error="#FF8A80", disabled="#73738A"),
}

# สีไล่ของธีมทดลอง (บันทึกลง theme_tokens.json ในธีม gradient_dark ด้วย)
# accent: ไล่สีสว่างสำหรับกราฟิกที่ไม่มีข้อความทับ (วงแหวน แท่งกราฟ ขอบปุ่มรอง แถบสไลเดอร์ Orb)
# button: ไล่สีโทนเข้มสำหรับพื้นที่มีข้อความ onGradient ทับ (ปุ่มหลัก แท็บที่เลือก)
GRADIENTS = {
 "gradient_dark": dict(
   gradientStart="#3D5AFE", gradientMiddle="#8B5CF6", gradientEnd="#D946EF",
   buttonGradientStart="#3D5AFE", buttonGradientMiddle="#7B4CF0", buttonGradientEnd="#B23ACB",
   onGradient="#FFFFFF", shadow="#000000"),
}
GRADIENT_SAMPLES = 8   # จำนวนจุดที่สุ่มตรวจระหว่าง stop สองตัว (รวมจุดกลางทางของ gradient)
STATUS_PROFILES = ["normal","protanopia","deuteranopia","tritanopia","monochromacy"]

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
    for bg in ("background", "surface"):
        worst = min(gradient_points(button), key=lambda c: contrast(c, t[bg]))
        add(f"buttonGradient (จุดแย่สุด) / {bg}", worst, t[bg], 3.0, "UI: ปุ่มไล่สีกับพื้น")
        worst = min(gradient_points(accent), key=lambda c: contrast(c, t[bg]))
        add(f"gradient (จุดแย่สุด) / {bg}", worst, t[bg], 3.0, "UI: กราฟิกไล่สี/ขอบ")
    # ไอคอนสีพื้นหลังบน Orb ไล่สี
    worst = min(gradient_points(accent), key=lambda c: contrast(t["background"], c))
    add("background / gradient (จุดแย่สุด)", t["background"], worst, 3.0, "UI: ไอคอนบน CS Orb")
    # ปุ่มหมุนของสวิตช์ (สีขาว) บนแถบสีเน้น
    add("onGradient / accent", g["onGradient"], t["accent"], 3.0, "UI: ปุ่มสวิตช์บนแถบที่เปิด")
    return out

def gradient_status_rows(name, t):
    """สีสถานะของแต่ละ Vision Profile (จาก <profile>_dark) บนพื้นของธีมทดลอง"""
    out = []
    for p in STATUS_PROFILES:
        src = THEMES[f"{p}_dark"]
        for k in ("success", "warning", "error"):
            for bg in ("background", "surface", "surfaceVariant"):
                r = contrast(src[k], t[bg])
                out.append(dict(theme=f"{name}[{p}]", token=f"{k} / {bg}", fg=src[k], bg=t[bg],
                                ratio=f"{r:.2f}", need="4.5:1", kind="ข้อความสถานะ",
                                result="Pass" if r >= 4.5 else "FAIL"))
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
            extra = gradient_rows(name, t, GRADIENTS[name]) + gradient_status_rows(name, t)
            fails += sum(r["result"] == "FAIL" for r in extra)
            rows += extra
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
        kind = PROFILE_SIM[name.split("_")[0]]
        sims = {k:(simulate(t[k],kind) if kind else t[k]) for k in ("success","warning","error")}
        d = lambda a,b: f"{delta_e(sims[a],sims[b]):.1f}"
        md2.append(f"| {name} | {kind or 'ไม่จำลอง'} | {d('success','error')} | {d('success','warning')} | {d('warning','error')} |")
    with open(os.path.join(out,"contrast_report.md"),"w",encoding="utf-8") as f:
        f.write("\n".join(md)+"\n\n"+"\n".join(md2)+"\n")
    print(f"checked {len(rows)} pairs, fails = {fails}")
    for r in rows:
        if r["result"] == "FAIL": print("FAIL", r["theme"], r["token"], r["ratio"], r["need"])
    print("\n".join(md2))
    sys.exit(1 if fails else 0)

if __name__ == "__main__":
    main()
