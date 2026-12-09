#!/usr/bin/env python3
"""
FinGrow Comprehensive FigCraft Document Generator
Builds a pixel-accurate, multi-screen, fully editable .figcraft design document
with every element (frames, text, shapes, buttons, cards, tables, charts).
"""

import json
import shutil
import subprocess
import sys
import os
from pathlib import Path

commands = []
current_id = 1

def add_command(cmd, params):
    global current_id
    current_id += 1
    commands.append({"command": cmd, "params": params})
    return current_id

def create_frame(name, x, y, width, height, parent=None, fill=None, stroke=None, stroke_weight=1, radius=0):
    props = {}
    if fill: props["fill"] = fill
    if stroke:
        props["stroke"] = stroke
        props["strokeWeight"] = stroke_weight
    if radius: props["cornerRadius"] = radius

    params = {
        "name": name,
        "x": x,
        "y": y,
        "width": width,
        "height": height,
        "props": props
    }
    if parent: params["parent"] = parent
    return add_command("frame.create", params)

def create_rect(name, x, y, width, height, parent=None, fill=None, stroke=None, stroke_weight=1, radius=0):
    props = {}
    if fill: props["fill"] = fill
    if stroke:
        props["stroke"] = stroke
        props["strokeWeight"] = stroke_weight
    if radius: props["cornerRadius"] = radius

    params = {
        "name": name,
        "x": x,
        "y": y,
        "width": width,
        "height": height,
        "props": props
    }
    if parent: params["parent"] = parent
    return add_command("shape.rectangle", params)

def create_ellipse(name, x, y, width, height, parent=None, fill=None, stroke=None, stroke_weight=1):
    props = {}
    if fill: props["fill"] = fill
    if stroke:
        props["stroke"] = stroke
        props["strokeWeight"] = stroke_weight
    params = {
        "name": name,
        "x": x,
        "y": y,
        "width": width,
        "height": height,
        "props": props
    }
    if parent: params["parent"] = parent
    return add_command("shape.ellipse", params)

def create_text(name, text, x, y, parent=None, font_size=13, font_weight=500, fill="#0f172a", width=None):
    props = {
        "fontSize": font_size,
        "fill": fill
    }
    params = {
        "name": name,
        "text": text,
        "x": x,
        "y": y,
        "props": props
    }
    if width: params["width"] = width
    if parent: params["parent"] = parent
    return add_command("text.create", params)


def build_shell(screen_id, active_nav="Overview"):

    wb = create_frame("WindowBar", 0, 0, 1366, 40, parent=screen_id, fill="#ffffff", stroke="#e2e8f0", stroke_weight=1)
    create_ellipse("StatusDot", 18, 16, 8, 8, parent=wb, fill="#10b981")
    create_text("StatusText", "LOCAL ENCRYPTED VAULT • AES-256-GCM", 34, 13, parent=wb, font_size=10, fill="#64748b")
    create_text("AppTitle", "FinGrow - Private Money Workspace", 560, 12, parent=wb, font_size=12, fill="#0f172a")
    create_rect("Btn_Min", 1290, 8, 24, 24, parent=wb, fill="#f1f5f9", radius=4)
    create_rect("Btn_Close", 1324, 8, 24, 24, parent=wb, fill="#fee2e2", radius=4)


    sb = create_frame("Sidebar", 0, 40, 240, 810, parent=screen_id, fill="#ffffff", stroke="#e2e8f0", stroke_weight=1)


    create_rect("LogoBar1", 20, 26, 6, 12, parent=sb, fill="#2563eb", radius=2)
    create_rect("LogoBar2", 28, 20, 6, 18, parent=sb, fill="#2563eb", radius=2)
    create_rect("LogoBar3", 36, 23, 6, 15, parent=sb, fill="#60a5fa", radius=2)
    create_text("BrandTitle", "FinGrow", 48, 18, parent=sb, font_size=20, fill="#0f172a")
    create_rect("Badge_Pro", 138, 21, 38, 18, parent=sb, fill="#eff6ff", stroke="#bfdbfe", radius=4)
    create_text("Badge_Text", "VAULT", 144, 24, parent=sb, font_size=9, fill="#2563eb")


    uc = create_frame("UserCard", 16, 60, 208, 52, parent=sb, fill="#f8fafc", stroke="#e2e8f0", radius=10)
    create_ellipse("Avatar", 10, 9, 34, 34, parent=uc, fill="#3b82f6")
    create_text("Initials", "GH", 20, 18, parent=uc, font_size=12, fill="#ffffff")
    create_text("UserName", "Guhanavish", 52, 11, parent=uc, font_size=12, fill="#0f172a")
    create_text("WorkspaceName", "Personal Workspace", 52, 27, parent=uc, font_size=10, fill="#64748b")
    create_text("Chevron", "▼", 188, 20, parent=uc, font_size=8, fill="#94a3b8")


    nav_items = [
        ("Overview", "📊", 124),
        ("Money", "💳", 168),
        ("Cards", "🏷️", 212),
        ("Grow", "📈", 256),
        ("Documents", "📁", 300),
        ("Insights", "✨", 344)
    ]
    for label, icon, y_pos in nav_items:
        is_active = (label == active_nav)
        bg = "#eff6ff" if is_active else "#ffffff"
        text_color = "#2563eb" if is_active else "#475569"
        border = "#bfdbfe" if is_active else None

        btn = create_frame(f"NavItem_{label}", 14, y_pos, 212, 38, parent=sb, fill=bg, stroke=border, radius=8)
        create_text("Icon", icon, 12, 11, parent=btn, font_size=12, fill=text_color)
        create_text("Label", label, 36, 11, parent=btn, font_size=12, fill=text_color)
        if label == "Money":
            create_rect("CountBadge", 175, 10, 24, 18, parent=btn, fill="#e2e8f0", radius=99)
            create_text("CountText", "42", 180, 13, parent=btn, font_size=9, fill="#475569")
        elif label == "Insights":
            create_rect("LocalBadge", 165, 10, 34, 18, parent=btn, fill="#dbeafe", radius=4)
            create_text("LocalText", "LOCAL", 169, 13, parent=btn, font_size=8, fill="#1d4ed8")


    create_rect("Divider", 16, 710, 208, 1, parent=sb, fill="#e2e8f0")
    s_btn = create_frame("Btn_Settings", 14, 720, 212, 36, parent=sb, fill="#ffffff", radius=8)
    create_text("SetIcon", "⚙️", 12, 10, parent=s_btn, font_size=12)
    create_text("SetText", "Settings", 36, 10, parent=s_btn, font_size=12, fill="#475569")

    l_btn = create_frame("Btn_Lock", 14, 760, 212, 36, parent=sb, fill="#fef2f2", stroke="#fecaca", radius=8)
    create_text("LockIcon", "🔒", 12, 10, parent=l_btn, font_size=12)
    create_text("LockText", "Lock Workspace", 36, 10, parent=l_btn, font_size=12, fill="#dc2626")
    create_text("LockKey", "Alt+L", 172, 12, parent=l_btn, font_size=9, fill="#ef4444")


print("Generating Screen 1: Dashboard Overview...")
s1 = create_frame("Screen_01_Dashboard_Overview", 0, 0, 1366, 850, fill="#f8fafc")
build_shell(s1, active_nav="Overview")


tb = create_frame("TopbarArea", 240, 40, 1126, 68, parent=s1, fill="#ffffff", stroke="#e2e8f0", stroke_weight=1)
create_text("Eyebrow", "FINANCIAL OVERVIEW", 36, 16, parent=tb, font_size=10, fill="#2563eb")
create_text("PageTitle", "Overview Dashboard", 36, 32, parent=tb, font_size=20, fill="#0f172a")


sb_input = create_frame("SearchBar", 640, 14, 280, 40, parent=tb, fill="#f8fafc", stroke="#cbd5e1", radius=10)
create_text("SearchIcon", "🔍", 12, 12, parent=sb_input, font_size=12)
create_text("SearchPlaceholder", "Go to a section…", 36, 12, parent=sb_input, font_size=12, fill="#94a3b8")
create_rect("KbdBadge", 228, 10, 42, 20, parent=sb_input, fill="#e2e8f0", radius=4)
create_text("KbdText", "Ctrl K", 233, 13, parent=sb_input, font_size=9, fill="#475569")


create_rect("Btn_Eye", 936, 14, 40, 40, parent=tb, fill="#ffffff", stroke="#cbd5e1", radius=10)
create_text("EyeIcon", "👁️", 948, 25, parent=tb, font_size=14)

create_rect("Btn_Notif", 986, 14, 40, 40, parent=tb, fill="#ffffff", stroke="#cbd5e1", radius=10)
create_text("NotifIcon", "🔔", 998, 25, parent=tb, font_size=14)
create_ellipse("NotifBadge", 1016, 18, 8, 8, parent=tb, fill="#ef4444")

create_rect("Btn_NewTx", 1038, 14, 140, 40, parent=tb, fill="#2563eb", radius=10)
create_text("NewTxText", "+ New Transaction", 1052, 26, parent=tb, font_size=11, fill="#ffffff")


hero = create_frame("FinancialHealthHero", 276, 126, 1054, 120, parent=s1, fill="#042f2e", stroke="#0d9488", radius=16)
create_rect("HealthStatusPill", 24, 20, 96, 24, parent=hero, fill="#134e4a", stroke="#2dd4bf", radius=99)
create_text("HealthStatusText", "● EXCELLENT", 34, 25, parent=hero, font_size=10, fill="#2dd4bf")
create_text("HealthHeadline", "Your finances are in top shape", 24, 52, parent=hero, font_size=18, fill="#ffffff")
create_text("HealthSubline", "Discretionary spend is 14% below target. Runway stands at 6.2 months.", 24, 78, parent=hero, font_size=12, fill="#99f6e4")


create_ellipse("GaugeCircle", 480, 16, 88, 88, parent=hero, stroke="#2dd4bf", stroke_weight=6)
create_text("GaugeScore", "84%", 504, 46, parent=hero, font_size=18, fill="#ffffff")
create_text("GaugeLabel", "Health Score", 492, 70, parent=hero, font_size=9, fill="#5eead4")


create_rect("Check1", 620, 20, 410, 26, parent=hero, fill="#115e59", radius=6)
create_text("Check1_Text", "✓ All 3 monthly bills and cards scheduled for autopay", 632, 26, parent=hero, font_size=11, fill="#ccfbf1")
create_rect("Check2", 620, 52, 410, 26, parent=hero, fill="#115e59", radius=6)
create_text("Check2_Text", "✓ Emergency fund covers 6+ months of recurring outflows", 632, 58, parent=hero, font_size=11, fill="#ccfbf1")
create_rect("Check3", 620, 84, 410, 26, parent=hero, fill="#115e59", radius=6)
create_text("Check3_Text", "✓ Savings rate currently at 34.7% (Goal: 30%)", 632, 90, parent=hero, font_size=11, fill="#ccfbf1")


metrics = [
    ("TOTAL NET WORTH", "₹24,85,420", "+12.4% vs last mo", "#ecfdf5", "#059669", 276),
    ("MONTHLY INFLOW", "₹1,85,000", "+5.2% vs avg", "#ecfdf5", "#059669", 544),
    ("MONTHLY OUTFLOW", "₹64,280", "-2.1% under budget", "#ecfdf5", "#059669", 812),
    ("SAVINGS RATIO", "34.7%", "Target: 30.0%", "#eff6ff", "#2563eb", 1080)
]
for title, val, trend, t_bg, t_col, x_pos in metrics:
    card = create_frame(f"Card_{title}", x_pos, 264, 250, 116, parent=s1, fill="#ffffff", stroke="#e2e8f0", radius=14)
    create_text("Title", title, 18, 16, parent=card, font_size=10, fill="#64748b")
    create_text("Value", val, 18, 38, parent=card, font_size=24, fill="#0f172a")
    create_rect("TrendPill", 18, 76, 130, 22, parent=card, fill=t_bg, radius=99)
    create_text("TrendText", trend, 26, 80, parent=card, font_size=10, fill=t_col)


create_text("AccStripTitle", "ACCOUNTS & BALANCES", 276, 398, parent=s1, font_size=11, fill="#475569")
accounts = [
    ("HDFC Bank Salary", "•••• 4821", "₹12,45,200", "PRIMARY", 276),
    ("ICICI Wealth Savings", "•••• 9012", "₹8,12,000", "SAVINGS", 634),
    ("Zerodha Equity & SIP", "DEMAT", "₹4,28,220", "GROWTH", 992)
]
for name, num, bal, tag, x_pos in accounts:
    acc = create_frame(f"Acc_{name}", x_pos, 420, 340, 84, parent=s1, fill="#ffffff", stroke="#e2e8f0", radius=12)
    create_text("AccName", name, 16, 16, parent=acc, font_size=13, fill="#0f172a")
    create_text("AccNum", num, 16, 36, parent=acc, font_size=11, fill="#64748b")
    create_text("AccBal", bal, 16, 54, parent=acc, font_size=16, fill="#0f172a")
    create_rect("AccTag", 260, 14, 64, 20, parent=acc, fill="#eff6ff", stroke="#bfdbfe", radius=4)
    create_text("AccTagText", tag, 268, 18, parent=acc, font_size=9, fill="#2563eb")


tx_panel = create_frame("RecentTransactionsPanel", 276, 524, 660, 304, parent=s1, fill="#ffffff", stroke="#e2e8f0", radius=16)
create_text("TxTitle", "Recent Transactions", 20, 18, parent=tx_panel, font_size=15, fill="#0f172a")
create_text("TxViewAll", "View all 42 >", 560, 20, parent=tx_panel, font_size=11, fill="#2563eb")

tx_rows = [
    ("🛒", "Nature's Basket Supermarket", "Groceries • HDFC Salary", "Today, 14:20", "-₹3,450", "#ef4444", 54),
    ("💼", "Consulting Payout - TechCorp", "Income • ICICI Wealth", "Yesterday", "+₹75,000", "#10b981", 96),
    ("⚡", "Tata Power Utility Bill", "Utilities • HDFC Salary", "14 Nov 2026", "-₹2,840", "#ef4444", 138),
    ("☕", "Third Wave Coffee Roasters", "Dining • ICICI Wealth", "13 Nov 2026", "-₹420", "#ef4444", 180),
    ("⛽", "Shell India Fuel Station", "Transport • HDFC Salary", "12 Nov 2026", "-₹2,000", "#ef4444", 222),
    ("📈", "Monthly Mutual Fund SIP", "Investments • Zerodha", "10 Nov 2026", "-₹25,000", "#2563eb", 264)
]
for icon, merchant, cat, date, amt, color, y_pos in tx_rows:
    row = create_frame("TxRow", 16, y_pos, 628, 38, parent=tx_panel, fill="#f8fafc", radius=8)
    create_text("Icon", icon, 12, 10, parent=row, font_size=13)
    create_text("Merchant", merchant, 38, 10, parent=row, font_size=12, fill="#0f172a")
    create_text("Category", cat, 260, 11, parent=row, font_size=10, fill="#64748b")
    create_text("Date", date, 450, 11, parent=row, font_size=10, fill="#94a3b8")
    create_text("Amount", amt, 550, 10, parent=row, font_size=12, fill=color)


cat_panel = create_frame("SpendingDistributionPanel", 956, 524, 374, 304, parent=s1, fill="#ffffff", stroke="#e2e8f0", radius=16)
create_text("CatTitle", "Monthly Spending Breakdown", 20, 18, parent=cat_panel, font_size=15, fill="#0f172a")
create_text("CatSub", "November 2026 (Total: ₹64,280)", 20, 38, parent=cat_panel, font_size=11, fill="#64748b")

cats = [
    ("Housing & Rent", "₹24,000", "38%", "#3b82f6", 70),
    ("Groceries & Home", "₹14,200", "22%", "#10b981", 114),
    ("Dining & Social", "₹10,500", "16%", "#f59e0b", 158),
    ("Transport & Fuel", "₹8,900", "14%", "#8b5cf6", 202),
    ("Entertainment & Tech", "₹6,680", "10%", "#ec4899", 246)
]
for cat, amt, pct, color, y_pos in cats:
    create_text("CatName", cat, 20, y_pos, parent=cat_panel, font_size=12, fill="#0f172a")
    create_text("CatAmt", amt, 240, y_pos, parent=cat_panel, font_size=12, fill="#0f172a")
    create_text("CatPct", pct, 320, y_pos, parent=cat_panel, font_size=11, fill="#64748b")

    create_rect("BarBg", 20, y_pos + 18, 334, 6, parent=cat_panel, fill="#f1f5f9", radius=3)

    pct_val = int(pct.replace('%', ''))
    fill_width = int(334 * (pct_val / 100))
    create_rect("BarFill", 20, y_pos + 18, fill_width, 6, parent=cat_panel, fill=color, radius=3)


print("Generating Screen 2: Cards...")
s2 = create_frame("Screen_02_Cards_Bills", 1420, 0, 1366, 850, fill="#f8fafc")
build_shell(s2, active_nav="Cards")


tb2 = create_frame("TopbarArea2", 240, 40, 1126, 68, parent=s2, fill="#ffffff", stroke="#e2e8f0", stroke_weight=1)
create_text("Eyebrow2", "CARDS & RECURRING", 36, 16, parent=tb2, font_size=10, fill="#2563eb")
create_text("PageTitle2", "Cards & Subscriptions", 36, 32, parent=tb2, font_size=20, fill="#0f172a")


card1 = create_frame("Card_RegaliaGold", 276, 126, 380, 220, parent=s2, fill="#0f172a", stroke="#334155", radius=18)
create_text("CardIssuer", "HDFC BANK", 24, 20, parent=card1, font_size=12, fill="#ffffff")
create_text("CardType", "REGALIA GOLD", 270, 20, parent=card1, font_size=10, fill="#fbbf24")
create_rect("Chip", 24, 60, 44, 32, parent=card1, fill="#d97706", radius=6)
create_text("CardNumber", "••••  ••••  ••••  4821", 24, 118, parent=card1, font_size=18, fill="#ffffff")
create_text("CardValid", "VALID THRU 09/28", 24, 154, parent=card1, font_size=9, fill="#94a3b8")
create_text("HolderName", "GUHANAVISH", 24, 176, parent=card1, font_size=13, fill="#ffffff")
create_text("NetworkLogo", "VISA", 310, 172, parent=card1, font_size=18, fill="#ffffff")


c_ctrl1 = create_frame("Controls_Card1", 680, 126, 650, 220, parent=s2, fill="#ffffff", stroke="#e2e8f0", radius=16)
create_text("CtrlTitle", "Card Limits & Controls (Regalia Gold)", 24, 20, parent=c_ctrl1, font_size=15, fill="#0f172a")

create_text("LimitLabel", "Current Credit Usage", 24, 52, parent=c_ctrl1, font_size=12, fill="#64748b")
create_text("LimitValue", "₹1,85,000 / ₹5,00,000 (37% Used)", 24, 70, parent=c_ctrl1, font_size=14, fill="#0f172a")
create_rect("LimitBg", 24, 94, 602, 8, parent=c_ctrl1, fill="#f1f5f9", radius=4)
create_rect("LimitFill", 24, 94, 222, 8, parent=c_ctrl1, fill="#2563eb", radius=4)


create_rect("Sw1_Bg", 24, 120, 180, 40, parent=c_ctrl1, fill="#f8fafc", stroke="#cbd5e1", radius=8)
create_text("Sw1_Text", "Online Transactions", 36, 132, parent=c_ctrl1, font_size=11, fill="#0f172a")

create_rect("Sw2_Bg", 220, 120, 180, 40, parent=c_ctrl1, fill="#f8fafc", stroke="#cbd5e1", radius=8)
create_text("Sw2_Text", "International Spend", 232, 132, parent=c_ctrl1, font_size=11, fill="#0f172a")

create_rect("Sw3_Bg", 416, 120, 210, 40, parent=c_ctrl1, fill="#fef2f2", stroke="#fecaca", radius=8)
create_text("Sw3_Text", "🔒 Freeze Card Temporarily", 430, 132, parent=c_ctrl1, font_size=11, fill="#dc2626")


sub_panel = create_frame("UpcomingSubscriptionsPanel", 276, 370, 1054, 450, parent=s2, fill="#ffffff", stroke="#e2e8f0", radius=16)
create_text("SubTitle", "Recurring Subscriptions & Upcoming Bills", 24, 22, parent=sub_panel, font_size=16, fill="#0f172a")
create_text("SubTotal", "4 Subscriptions active (Monthly: ₹4,747)", 24, 46, parent=sub_panel, font_size=12, fill="#64748b")

bills = [
    ("🎬", "Netflix Premium 4K", "Due in 3 days (19 Nov)", "₹649 / mo", "Regalia • 4821", "#ef4444", 80),
    ("☁️", "AWS Cloud Infrastructure", "Due in 7 days (23 Nov)", "₹2,450 / mo", "Sapphiro • 9012", "#f59e0b", 146),
    ("🎵", "Spotify Family Plan", "Due in 14 days (30 Nov)", "₹179 / mo", "Regalia • 4821", "#10b981", 212),
    ("🛡️", "Star Health Insurance Premium", "Due in 28 days (14 Dec)", "₹1,469 / mo", "HDFC Salary", "#3b82f6", 278)
]
for icon, title, due, cost, pay_method, col, y_pos in bills:
    row = create_frame("BillRow", 24, y_pos, 1006, 54, parent=sub_panel, fill="#f8fafc", stroke="#e2e8f0", radius=10)
    create_text("Icon", icon, 18, 16, parent=row, font_size=16)
    create_text("Name", title, 50, 12, parent=row, font_size=13, fill="#0f172a")
    create_text("Method", pay_method, 50, 30, parent=row, font_size=10, fill="#64748b")
    create_text("Due", due, 450, 20, parent=row, font_size=12, fill=col)
    create_text("Cost", cost, 750, 18, parent=row, font_size=14, fill="#0f172a")
    create_rect("BtnPay", 890, 10, 96, 34, parent=row, fill="#2563eb", radius=6)
    create_text("PayText", "Manage", 916, 20, parent=row, font_size=11, fill="#ffffff")


print("Generating Screen 3: Vault Unlock Gate...")
s3 = create_frame("Screen_03_Vault_Unlock", 2840, 0, 1280, 800, fill="#070b12")


wb_dark = create_frame("WindowBarDark", 0, 0, 1280, 40, parent=s3, fill="#0f172a", stroke="#1e293b")
create_ellipse("DotDark", 18, 16, 8, 8, parent=wb_dark, fill="#10b981")
create_text("TitleDark", "FinGrow Protected Vault Gate", 36, 12, parent=wb_dark, font_size=11, fill="#94a3b8")
create_rect("CloseDark", 1240, 8, 24, 24, parent=wb_dark, fill="#1e293b", radius=4)


card_auth = create_frame("AuthGlassCard", 410, 100, 460, 600, parent=s3, fill="#0f172a", stroke="#334155", radius=24)


create_ellipse("ShieldGlow", 195, 36, 70, 70, parent=card_auth, fill="#1e3a8a")
create_text("ShieldIcon", "🛡️", 214, 52, parent=card_auth, font_size=28)

create_text("AuthTitle", "Unlock your workspace", 110, 124, parent=card_auth, font_size=22, fill="#ffffff")
create_text("AuthSubtitle", "Client-side encrypted with AES-256-GCM", 100, 154, parent=card_auth, font_size=12, fill="#94a3b8")


user_badge = create_frame("UserBadge", 80, 186, 300, 44, parent=card_auth, fill="#1e293b", stroke="#334155", radius=10)
create_ellipse("BadgeAvatar", 12, 10, 24, 24, parent=user_badge, fill="#3b82f6")
create_text("BadgeInitials", "GH", 18, 16, parent=user_badge, font_size=10, fill="#ffffff")
create_text("BadgeEmail", "guhanavish@fingrow.local", 46, 14, parent=user_badge, font_size=12, fill="#f8fafc")


create_text("LblPwd", "MASTER PASSWORD", 80, 252, parent=card_auth, font_size=10, fill="#94a3b8")
pwd_input = create_frame("InputPwd", 80, 272, 300, 44, parent=card_auth, fill="#020617", stroke="#475569", radius=8)
create_text("PwdDots", "••••••••••••••••", 16, 16, parent=pwd_input, font_size=14, fill="#ffffff")
create_text("PwdEye", "👁️", 268, 14, parent=pwd_input, font_size=14)


create_text("LblOtp", "6-DIGIT RECOVERY PIN / OTP", 80, 334, parent=card_auth, font_size=10, fill="#94a3b8")
for i in range(6):
    box = create_frame(f"OtpBox_{i+1}", 80 + (i * 52), 354, 42, 48, parent=card_auth, fill="#020617", stroke="#3b82f6" if i==2 else "#334155", radius=8)
    val = ["4", "8", "2", "•", "•", "•"][i]
    create_text(f"Digit_{i+1}", val, 16, 14, parent=box, font_size=18, fill="#ffffff" if i<3 else "#64748b")


create_rect("CheckRemember", 80, 424, 18, 18, parent=card_auth, fill="#2563eb", radius=4)
create_text("CheckMark", "✓", 84, 426, parent=card_auth, font_size=12, fill="#ffffff")
create_text("RememberText", "Remember my credentials on this PC", 108, 425, parent=card_auth, font_size=11, fill="#cbd5e1")


btn_unlock = create_frame("BtnUnlock", 80, 464, 300, 46, parent=card_auth, fill="#2563eb", radius=10)
create_text("UnlockText", "Decrypt & Open Vault", 154, 15, parent=btn_unlock, font_size=13, fill="#ffffff")


create_text("TrustBadge", "🔒 100% Offline Zero-Knowledge Storage", 112, 540, parent=card_auth, font_size=11, fill="#10b981")


print("Generating Screen 4: Money & Transactions...")
s4 = create_frame("Screen_04_Money_Transactions", 4140, 0, 1366, 850, fill="#f8fafc")
build_shell(s4, active_nav="Money")


tb4 = create_frame("TopbarArea4", 240, 40, 1126, 68, parent=s4, fill="#ffffff", stroke="#e2e8f0", stroke_weight=1)
create_text("Eyebrow4", "LEDGER & ACCOUNTS", 36, 16, parent=tb4, font_size=10, fill="#2563eb")
create_text("PageTitle4", "Money & All Transactions", 36, 32, parent=tb4, font_size=20, fill="#0f172a")


create_rect("BtnExportCsv", 840, 14, 110, 40, parent=tb4, fill="#ffffff", stroke="#cbd5e1", radius=10)
create_text("ExportCsvText", "⬇ Export CSV", 854, 26, parent=tb4, font_size=11, fill="#475569")

create_rect("BtnAddAcc", 960, 14, 110, 40, parent=tb4, fill="#ffffff", stroke="#cbd5e1", radius=10)
create_text("AddAccText", "+ Add Account", 972, 26, parent=tb4, font_size=11, fill="#475569")

create_rect("BtnAddTx", 1080, 14, 100, 40, parent=tb4, fill="#2563eb", radius=10)
create_text("AddTxText", "+ Record", 1104, 26, parent=tb4, font_size=11, fill="#ffffff")


pills = [("All Transactions (42)", True, 276), ("Income (12)", False, 440), ("Expenses (28)", False, 540), ("Transfers (2)", False, 650)]
for label, active, x_pos in pills:
    p_bg = "#2563eb" if active else "#ffffff"
    p_col = "#ffffff" if active else "#475569"
    p_border = None if active else "#e2e8f0"
    w = 150 if "All" in label else 96
    pill = create_frame("Pill", x_pos, 126, w, 32, parent=s4, fill=p_bg, stroke=p_border, radius=99)
    create_text("PillText", label, 12, 8, parent=pill, font_size=11, fill=p_col)


table = create_frame("TransactionsTable", 276, 174, 1054, 646, parent=s4, fill="#ffffff", stroke="#e2e8f0", radius=16)


th = create_frame("TableHeader", 0, 0, 1054, 44, parent=table, fill="#f8fafc", stroke="#e2e8f0", stroke_weight=1)
create_text("TH_Desc", "DESCRIPTION / MERCHANT", 24, 14, parent=th, font_size=10, fill="#64748b")
create_text("TH_Cat", "CATEGORY", 360, 14, parent=th, font_size=10, fill="#64748b")
create_text("TH_Acc", "ACCOUNT", 540, 14, parent=th, font_size=10, fill="#64748b")
create_text("TH_Date", "DATE & TIME", 720, 14, parent=th, font_size=10, fill="#64748b")
create_text("TH_Amt", "AMOUNT", 920, 14, parent=th, font_size=10, fill="#64748b")

money_txs = [
    ("🛒", "Apple Store Bandra Kurla", "Electronics", "ICICI Sapphiro", "16 Nov 2026, 18:30", "-₹84,900", "#ef4444", 48),
    ("💼", "Consulting Payout - TechCorp", "Income", "ICICI Wealth", "15 Nov 2026, 11:00", "+₹75,000", "#10b981", 96),
    ("🛒", "Nature's Basket Supermarket", "Groceries", "HDFC Salary", "15 Nov 2026, 14:20", "-₹3,450", "#ef4444", 144),
    ("⚡", "Tata Power Utility Bill", "Utilities", "HDFC Salary", "14 Nov 2026, 09:15", "-₹2,840", "#ef4444", 192),
    ("☕", "Third Wave Coffee Roasters", "Dining", "ICICI Wealth", "13 Nov 2026, 16:45", "-₹420", "#ef4444", 240),
    ("⛽", "Shell India Fuel Station", "Transport", "HDFC Salary", "12 Nov 2026, 20:10", "-₹2,000", "#ef4444", 288),
    ("📈", "Monthly Mutual Fund SIP", "Investments", "Zerodha", "10 Nov 2026, 08:00", "-₹25,000", "#2563eb", 336),
    ("🔁", "Transfer: Salary to Wealth Savings", "Transfer", "HDFC → ICICI", "05 Nov 2026, 12:00", "₹50,000", "#64748b", 384)
]
for icon, desc, cat, acc, dt, amt, col, y_pos in money_txs:
    tr = create_frame("TableRow", 0, y_pos, 1054, 46, parent=table, fill="#ffffff", stroke="#f1f5f9", stroke_weight=1)
    create_text("Icon", icon, 24, 12, parent=tr, font_size=14)
    create_text("Desc", desc, 52, 12, parent=tr, font_size=12, fill="#0f172a")
    create_rect("CatTag", 360, 10, 100, 24, parent=tr, fill="#f1f5f9", radius=4)
    create_text("CatText", cat, 370, 14, parent=tr, font_size=10, fill="#475569")
    create_text("Acc", acc, 540, 14, parent=tr, font_size=11, fill="#64748b")
    create_text("Date", dt, 720, 14, parent=tr, font_size=11, fill="#94a3b8")
    create_text("Amt", amt, 920, 12, parent=tr, font_size=13, fill=col)


print("Generating Screen 5: Documents Vault...")
s5 = create_frame("Screen_05_Documents_Vault", 5520, 0, 1366, 850, fill="#f8fafc")
build_shell(s5, active_nav="Documents")


tb5 = create_frame("TopbarArea5", 240, 40, 1126, 68, parent=s5, fill="#ffffff", stroke="#e2e8f0", stroke_weight=1)
create_text("Eyebrow5", "ENCRYPTED STORAGE", 36, 16, parent=tb5, font_size=10, fill="#2563eb")
create_text("PageTitle5", "Private Financial Documents", 36, 32, parent=tb5, font_size=20, fill="#0f172a")


dropzone = create_frame("UploadDropzone", 276, 126, 1054, 110, parent=s5, fill="#eff6ff", stroke="#93c5fd", stroke_weight=2, radius=16)
create_text("DropIcon", "☁️", 500, 20, parent=dropzone, font_size=24)
create_text("DropTitle", "Drop tax files, bank statements, or policies here to encrypt", 370, 52, parent=dropzone, font_size=13, fill="#1d4ed8")
create_text("DropSubtitle", "Files are AES-256-GCM encrypted in memory before saving to IndexedDB • Max 10 MB", 320, 74, parent=dropzone, font_size=11, fill="#64748b")


doc_pills = [("All (12)", True, 276), ("Tax Returns (3)", False, 370), ("Insurance Policies (4)", False, 500), ("Statements (5)", False, 670)]
for label, active, x_pos in doc_pills:
    p_bg = "#2563eb" if active else "#ffffff"
    p_col = "#ffffff" if active else "#475569"
    p_border = None if active else "#e2e8f0"
    pill = create_frame("DocPill", x_pos, 252, 110 if "All" not in label else 80, 32, parent=s5, fill=p_bg, stroke=p_border, radius=99)
    create_text("PillText", label, 12, 8, parent=pill, font_size=11, fill=p_col)


docs = [
    ("📄", "ITR-V_Acknowledgement_AY2026.pdf", "2.4 MB • PDF Document", "Tax Returns", "Encrypted 15 Oct 2026", 300),
    ("🛡️", "HDFC_Life_Sanchay_Policy_Doc.pdf", "4.1 MB • PDF Document", "Insurance", "Renewal: 15 Dec 2026", 396),
    ("🏦", "ICICI_Wealth_Annual_Statement_2026.pdf", "3.2 MB • PDF Document", "Statements", "Uploaded 02 Nov 2026", 492),
    ("🆔", "Aadhaar_Masked_Digital_Copy.pdf", "1.1 MB • PDF Document", "Identity", "Verified Secure", 588)
]
for icon, name, meta, cat, status, y_pos in docs:
    d_card = create_frame("DocCard", 276, y_pos, 1054, 82, parent=s5, fill="#ffffff", stroke="#e2e8f0", radius=14)
    create_text("DocIcon", icon, 24, 26, parent=d_card, font_size=24)
    create_text("DocName", name, 70, 20, parent=d_card, font_size=14, fill="#0f172a")
    create_text("DocMeta", meta, 70, 44, parent=d_card, font_size=11, fill="#64748b")
    create_rect("DocTag", 480, 28, 120, 24, parent=d_card, fill="#f1f5f9", radius=4)
    create_text("DocTagText", cat, 492, 32, parent=d_card, font_size=10, fill="#475569")
    create_text("DocStatus", status, 660, 32, parent=d_card, font_size=11, fill="#10b981")
    create_rect("BtnPreview", 880, 24, 76, 34, parent=d_card, fill="#ffffff", stroke="#cbd5e1", radius=6)
    create_text("PrevText", "Preview", 894, 32, parent=d_card, font_size=11, fill="#475569")
    create_rect("BtnDownload", 966, 24, 72, 34, parent=d_card, fill="#eff6ff", stroke="#bfdbfe", radius=6)
    create_text("DownText", "Download", 976, 32, parent=d_card, font_size=11, fill="#2563eb")


repo_root = Path(__file__).resolve().parent.parent
design_dir = repo_root / "design"
design_dir.mkdir(parents=True, exist_ok=True)
out_script = str(design_dir / "full_fingrow_reconstruction.json")
out_figcraft = str(design_dir / "FinGrow-Complete.figcraft")

print(f"Saving command stream ({len(commands)} commands) to {out_script}...")
with open(out_script, "w", encoding="utf-8") as f:
    json.dump(commands, f, indent=2)

print(f"Compiling complete native FigCraft document via figcraft-cli...")
cli_path = os.environ.get("FIGCRAFT_CLI") or shutil.which("figcraft-cli") or str(repo_root / "figcraft-cli.exe")
proc = subprocess.run([cli_path, "run", out_script, "--out", out_figcraft], capture_output=True, text=True)

if proc.returncode == 0:
    print(f"SUCCESS! Native FigCraft document created: {out_figcraft}")
    info_proc = subprocess.run([cli_path, "info", out_figcraft], capture_output=True, text=True)
    print(info_proc.stdout)
else:
    print(f"Compilation error:\n{proc.stderr}")
    sys.exit(1)
