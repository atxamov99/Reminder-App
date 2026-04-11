# Design System — Liquid Glass (iOS 26 uslubi)

## Konsepsiya

iOS 26 "Liquid Glass" uslubiga asoslangan dizayn tizimi. Shisha effekti (glassmorphism), gradient fonlar, va suyuq animatsiyalar orqali zamonaviy ko'rinish.

## Ranglar

### Light Tema
| Token | Qiymat | Ishlatilishi |
|-------|--------|-------------|
| `background` | `#F2F2F7` | Asosiy fon |
| `surface` | `rgba(255,255,255,0.7)` | Glass kartalar |
| `primary` | `#007AFF` | Asosiy aksent (iOS ko'k) |
| `secondary` | `#5856D6` | Ikkinchi aksent (binafsha) |
| `onPrimary` | `#FFFFFF` | Tugma matni |
| `error` | `#FF3B30` | Xato holati |
| `success` | `#34C759` | Muvaffaqiyat |

### Dark Tema
| Token | Qiymat | Ishlatilishi |
|-------|--------|-------------|
| `background` | `#0A0A0F` | Asosiy fon |
| `surface` | `rgba(30,30,40,0.7)` | Glass kartalar |
| `primary` | `#0A84FF` | Asosiy aksent |
| `secondary` | `#5E5CE6` | Ikkinchi aksent |
| `onPrimary` | `#FFFFFF` | Tugma matni |
| `error` | `#FF453A` | Xato holati |
| `success` | `#30D158` | Muvaffaqiyat |

## Gradient Fonlar

```dart
// Light
LinearGradient(
  begin: Alignment.topLeft,
  end: Alignment.bottomRight,
  colors: [Color(0xFFE8F0FF), Color(0xFFF5E8FF), Color(0xFFFFE8F5)],
)

// Dark
LinearGradient(
  begin: Alignment.topLeft,
  end: Alignment.bottomRight,
  colors: [Color(0xFF0A0A0F), Color(0xFF0D0A1A), Color(0xFF0A0D1A)],
)
```

## Liquid Glass Komponentlar

### GlassCard
```
- BackdropFilter: ImageFilter.blur(sigmaX: 20, sigmaY: 20)
- Background: rgba(255,255,255, 0.15) [Light] / rgba(255,255,255, 0.08) [Dark]
- Border: rgba(255,255,255, 0.3) — 1px
- BorderRadius: 20px
- BoxShadow: 0 8px 32px rgba(0,0,0,0.1)
```

### GlassAppBar
```
- Shaffof fon, blur effekti
- Chegara chizig'i yo'q
- Floating ko'rinish
```

### GlassBottomNav
```
- Floating pill shaklida
- Markazdan pastda 16px masofa
- blur(30) + 20% oq overlay
- BorderRadius: 30px
- Shadow: 0 20px 60px rgba(0,0,0,0.15)
```

### GlassButton (Primary)
```
- Gradient: primary -> secondary
- BorderRadius: 14px
- BoxShadow: 0 8px 24px rgba(0,122,255, 0.4)
- Height: 52px
```

## Tipografiya

| Daraja | Shrift | O'lcham | Qalinlik |
|--------|--------|---------|---------|
| Heading 1 | SF Pro / Inter | 28sp | Bold |
| Heading 2 | SF Pro / Inter | 22sp | SemiBold |
| Body | SF Pro / Inter | 16sp | Regular |
| Caption | SF Pro / Inter | 13sp | Regular |
| Label | SF Pro / Inter | 11sp | Medium |

> **Eslatma:** Android'da SF Pro yo'q. `google_fonts: inter` yoki `google_fonts: nunito_sans` ishlatiladi — eng yaqin o'xshash.

## Ikonkalar

- `cupertino_icons` paketi — iOS uslubidagi ikonkalar
- Fallback: Material Icons (outlined varianti)

## Animatsiyalar

| Animatsiya | Davomiylik | Egri |
|-----------|-----------|------|
| Ekran o'tish | 300ms | `Curves.easeInOutCubic` |
| Karta paydo bo'lish | 400ms | `Curves.elasticOut` |
| Toggle/Switch | 200ms | `Curves.easeInOut` |
| Bottom sheet | 350ms | `Curves.fastOutSlowIn` |
| Raqam hisoblash | 800ms | `Curves.easeOut` |
