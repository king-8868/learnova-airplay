using System;
using System.Collections.Generic;
using System.Windows;
using System.Windows.Media;

namespace TouShangLaiAirPlay
{
    public sealed record ThemePalette(
        string Key,
        string NameZh,
        string NameEn,
        bool IsDark,
        string BgPrimary,
        string BgSurface,
        string BgCard,
        string BgOverlay,
        string BorderSoft,
        string TextPrimary,
        string TextMuted,
        string BtnBg,
        string BtnBorder,
        string BtnHoverBg,
        string BtnHoverBorder,
        string BtnPressedBg,
        string Accent,
        string AccentBorder,
        string AccentHover,
        string AccentPressed,
        string SoftAccentBg,
        string SoftAccentBorder,
        string SoftAccentText
    );

    public static class ThemeManager
    {
        public static readonly List<ThemePalette> Themes = new()
        {
            new ThemePalette(
                Key: "Blue", NameZh: "科技蓝", NameEn: "Tech Blue", IsDark: false,
                BgPrimary: "#F4F7FC", BgSurface: "#FFFFFF", BgCard: "#FFFFFF", BgOverlay: "#E8FFFFFF",
                BorderSoft: "#DCE5F2", TextPrimary: "#1E293B", TextMuted: "#64748B",
                BtnBg: "#F1F5FB", BtnBorder: "#D4E0F0", BtnHoverBg: "#E3EEFF", BtnHoverBorder: "#93C5FD", BtnPressedBg: "#CFE2FF",
                Accent: "#2563EB", AccentBorder: "#1D4ED8", AccentHover: "#1D4ED8", AccentPressed: "#1E40AF",
                SoftAccentBg: "#EFF6FF", SoftAccentBorder: "#BFDBFE", SoftAccentText: "#1D4ED8"
            ),
            new ThemePalette(
                Key: "Dark", NameZh: "极简深色", NameEn: "Dark", IsDark: true,
                BgPrimary: "#0F172A", BgSurface: "#1E293B", BgCard: "#172033", BgOverlay: "#E61E293B",
                BorderSoft: "#334155", TextPrimary: "#F1F5F9", TextMuted: "#94A3B8",
                BtnBg: "#263348", BtnBorder: "#3B4B64", BtnHoverBg: "#334155", BtnHoverBorder: "#60A5FA", BtnPressedBg: "#1E293B",
                Accent: "#3B82F6", AccentBorder: "#2563EB", AccentHover: "#60A5FA", AccentPressed: "#2563EB",
                SoftAccentBg: "#1E3A5F", SoftAccentBorder: "#2563EB", SoftAccentText: "#93C5FD"
            ),
            new ThemePalette(
                Key: "Violet", NameZh: "紫罗兰", NameEn: "Violet", IsDark: false,
                BgPrimary: "#F7F5FF", BgSurface: "#FFFFFF", BgCard: "#FFFFFF", BgOverlay: "#E8FFFFFF",
                BorderSoft: "#E4DCFA", TextPrimary: "#2E1F47", TextMuted: "#6F6288",
                BtnBg: "#F4F0FF", BtnBorder: "#DDD2FA", BtnHoverBg: "#EAE2FF", BtnHoverBorder: "#B794F4", BtnPressedBg: "#DDD0FF",
                Accent: "#7C3AED", AccentBorder: "#6D28D9", AccentHover: "#6D28D9", AccentPressed: "#5B21B6",
                SoftAccentBg: "#F3E8FF", SoftAccentBorder: "#D8B4FE", SoftAccentText: "#6D28D9"
            ),
            new ThemePalette(
                Key: "Emerald", NameZh: "翠绿", NameEn: "Emerald", IsDark: false,
                BgPrimary: "#F2FAF7", BgSurface: "#FFFFFF", BgCard: "#FFFFFF", BgOverlay: "#E8FFFFFF",
                BorderSoft: "#D1EDE3", TextPrimary: "#163A30", TextMuted: "#557A6F",
                BtnBg: "#EDF8F4", BtnBorder: "#C5E8DC", BtnHoverBg: "#DDF3EB", BtnHoverBorder: "#6EE7B7", BtnPressedBg: "#C7ECE0",
                Accent: "#059669", AccentBorder: "#047857", AccentHover: "#047857", AccentPressed: "#065F46",
                SoftAccentBg: "#ECFDF5", SoftAccentBorder: "#A7F3D0", SoftAccentText: "#047857"
            ),
            new ThemePalette(
                Key: "Orange", NameZh: "暖橙", NameEn: "Warm Orange", IsDark: false,
                BgPrimary: "#FFF8F3", BgSurface: "#FFFFFF", BgCard: "#FFFFFF", BgOverlay: "#E8FFFFFF",
                BorderSoft: "#F5DFD0", TextPrimary: "#3D2314", TextMuted: "#876754",
                BtnBg: "#FFF3EB", BtnBorder: "#F5D5BE", BtnHoverBg: "#FFE6D5", BtnHoverBorder: "#FDBA74", BtnPressedBg: "#FED7AA",
                Accent: "#EA580C", AccentBorder: "#C2410C", AccentHover: "#C2410C", AccentPressed: "#9A3412",
                SoftAccentBg: "#FFF7ED", SoftAccentBorder: "#FED7AA", SoftAccentText: "#C2410C"
            )
        };

        public static ThemePalette Current { get; private set; } = Themes[0];

        public static void Apply(string themeKey)
        {
            var palette = Themes.Find(t => string.Equals(t.Key, themeKey, StringComparison.OrdinalIgnoreCase)) ?? Themes[0];
            Current = palette;

            var res = Application.Current.Resources;
            SetBrush(res, "BgPrimary", palette.BgPrimary);
            SetBrush(res, "BgSurface", palette.BgSurface);
            SetBrush(res, "BgCard", palette.BgCard);
            SetBrush(res, "BgOverlay", palette.BgOverlay);
            SetBrush(res, "BorderSoft", palette.BorderSoft);
            SetBrush(res, "TextPrimary", palette.TextPrimary);
            SetBrush(res, "TextMuted", palette.TextMuted);
            SetBrush(res, "BtnBg", palette.BtnBg);
            SetBrush(res, "BtnBorder", palette.BtnBorder);
            SetBrush(res, "BtnHoverBg", palette.BtnHoverBg);
            SetBrush(res, "BtnHoverBorder", palette.BtnHoverBorder);
            SetBrush(res, "BtnPressedBg", palette.BtnPressedBg);
            SetBrush(res, "AccentBrush", palette.Accent);
            SetBrush(res, "AccentBorderBrush", palette.AccentBorder);
            SetBrush(res, "AccentHoverBrush", palette.AccentHover);
            SetBrush(res, "AccentPressedBrush", palette.AccentPressed);
            SetBrush(res, "SoftAccentBg", palette.SoftAccentBg);
            SetBrush(res, "SoftAccentBorder", palette.SoftAccentBorder);
            SetBrush(res, "SoftAccentText", palette.SoftAccentText);
        }

        public static string NextThemeKey(string currentKey)
        {
            int idx = Themes.FindIndex(t => string.Equals(t.Key, currentKey, StringComparison.OrdinalIgnoreCase));
            return Themes[(idx + 1) % Themes.Count].Key;
        }

        private static void SetBrush(ResourceDictionary res, string key, string hex)
        {
            res[key] = new SolidColorBrush((Color)ColorConverter.ConvertFromString(hex));
        }
    }
}
