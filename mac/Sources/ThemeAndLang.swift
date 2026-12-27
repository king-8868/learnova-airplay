import SwiftUI

struct AppTheme {
    let key: String
    let nameZh: String
    let nameEn: String
    let isDark: Bool
    let bgPrimary: UInt32
    let bgSurface: UInt32
    let bgCard: UInt32
    let borderSoft: UInt32
    let textPrimary: UInt32
    let textMuted: UInt32
    let btnBg: UInt32
    let btnBorder: UInt32
    let btnHover: UInt32
    let accent: UInt32
    let accentBorder: UInt32
    let softBg: UInt32
    let softBorder: UInt32
    let softText: UInt32

    static let all: [AppTheme] = [
        AppTheme(key: "Blue", nameZh: "科技蓝", nameEn: "Tech Blue", isDark: false,
                 bgPrimary: 0xF4F7FC, bgSurface: 0xFFFFFF, bgCard: 0xFFFFFF, borderSoft: 0xDCE5F2,
                 textPrimary: 0x1E293B, textMuted: 0x64748B, btnBg: 0xF1F5FB, btnBorder: 0xD4E0F0, btnHover: 0xE3EEFF,
                 accent: 0x2563EB, accentBorder: 0x1D4ED8, softBg: 0xEFF6FF, softBorder: 0xBFDBFE, softText: 0x1D4ED8),
        AppTheme(key: "Dark", nameZh: "极简深色", nameEn: "Dark", isDark: true,
                 bgPrimary: 0x0F172A, bgSurface: 0x1E293B, bgCard: 0x172033, borderSoft: 0x334155,
                 textPrimary: 0xF1F5F9, textMuted: 0x94A3B8, btnBg: 0x263348, btnBorder: 0x3B4B64, btnHover: 0x334155,
                 accent: 0x3B82F6, accentBorder: 0x2563EB, softBg: 0x1E3A5F, softBorder: 0x2563EB, softText: 0x93C5FD),
        AppTheme(key: "Violet", nameZh: "紫罗兰", nameEn: "Violet", isDark: false,
                 bgPrimary: 0xF7F5FF, bgSurface: 0xFFFFFF, bgCard: 0xFFFFFF, borderSoft: 0xE4DCFA,
                 textPrimary: 0x2E1F47, textMuted: 0x6F6288, btnBg: 0xF4F0FF, btnBorder: 0xDDD2FA, btnHover: 0xEAE2FF,
                 accent: 0x7C3AED, accentBorder: 0x6D28D9, softBg: 0xF3E8FF, softBorder: 0xD8B4FE, softText: 0x6D28D9),
        AppTheme(key: "Emerald", nameZh: "翠绿", nameEn: "Emerald", isDark: false,
                 bgPrimary: 0xF2FAF7, bgSurface: 0xFFFFFF, bgCard: 0xFFFFFF, borderSoft: 0xD1EDE3,
                 textPrimary: 0x163A30, textMuted: 0x557A6F, btnBg: 0xEDF8F4, btnBorder: 0xC5E8DC, btnHover: 0xDDF3EB,
                 accent: 0x059669, accentBorder: 0x047857, softBg: 0xECFDF5, softBorder: 0xA7F3D0, softText: 0x047857),
        AppTheme(key: "Orange", nameZh: "暖橙", nameEn: "Warm Orange", isDark: false,
                 bgPrimary: 0xFFF8F3, bgSurface: 0xFFFFFF, bgCard: 0xFFFFFF, borderSoft: 0xF5DFD0,
                 textPrimary: 0x3D2314, textMuted: 0x876754, btnBg: 0xFFF3EB, btnBorder: 0xF5D5BE, btnHover: 0xFFE6D5,
                 accent: 0xEA580C, accentBorder: 0xC2410C, softBg: 0xFFF7ED, softBorder: 0xFED7AA, softText: 0xC2410C),
    ]
}
