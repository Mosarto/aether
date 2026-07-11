# Aether Design System

## Cyber-Minimal Ethereal

Aether combines restrained futuristic geometry with a quiet, immaterial atmosphere. The interface should feel like a calm cosmic sanctuary: dark space, smoked glass, pale light, slow motion, and clear hierarchy.

The system rejects dense cyberpunk neon, aggressive dashboard styling, and decorative noise. Nyx should feel present without making the product theatrical or difficult to read.

## Core principles

1. **Calm before spectacle.** Visual effects support reflection; they never compete with content.
2. **Modular hierarchy.** Information lives in clear Bento-style surfaces.
3. **Consistent geometry.** Cards use the same radius, border, spacing, and glass treatment.
4. **Living motion.** Slow breathing, staggered entrances, and subtle glow make the interface feel organic.
5. **Tactile interaction.** Press scale and haptic feedback connect the ethereal visual language to physical input.
6. **Readable darkness.** Near-black backgrounds preserve depth without using pure black.

## Color system

### Foundations

| Token | Value | Use |
|---|---|---|
| Near Black | `#07080A` | Primary background |
| Dark Space | `#0B0C10` | Alternate background and layered regions |
| Glass Surface | `#12141A` at about 60% opacity | Cards and modal surfaces |
| Primary Text | `#F5F5F7` or `#FFFFFF` | Titles and high-emphasis content |
| Secondary Text | `#A0AAB2` | Body copy and supporting labels |
| Stardust Gold | `#E6D5B8` | Primary actions, selected state, warm glow |
| Ethereal Cyan | `#7DE2D1` | AI state, analysis, and cool accents |
| Glass Border | White at 5% opacity | One-pixel surface boundary |

Never use pure `#000000` as a page background. Avoid muddy warm grays and highly saturated neon blocks.

Theme variants may change accent gradients and ambient artwork, but must preserve text contrast, spacing, geometry, and interaction behavior.

## Typography

| Family | Use |
|---|---|
| Plus Jakarta Sans | Primary interface and readable body text |
| Inter | Dense supporting text and platform-neutral fallback |
| Space Grotesk | Numbers, metrics, compact labels, and technical accents |

Typography must communicate hierarchy without excessive weight changes:

- Page titles: high contrast, restrained line length.
- Card titles: compact and immediately scannable.
- Body text: comfortable line height and secondary color.
- Metrics: Space Grotesk with tabular clarity where appropriate.

Do not encode meaning through color alone.

## Iconography

All project icons must use `phosphoricons_flutter`. Material icons through `Icons.*` are not allowed.

```dart
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';

Icon(PhosphorIconsRegular.sparkle)
Icon(PhosphorIconsBold.arrowUp)
Icon(PhosphorIconsFill.checkCircle)
```

Preferred weights:

- `Bold` or `Fill` for primary actions and selected state.
- `Regular` for general interface actions.
- `Light` or `Thin` for secondary navigation and decorative support.

Standard sizes:

| Context | Size |
|---|---:|
| Header and navigation | 20 px |
| Cards and chips | 16 px |
| Hero emphasis | 24 px |

## Bento layout

The interface uses independent modules arranged into a responsive Bento composition.

```text
┌───────────────────────────────┐
│          Hero module          │
├───────────────┬───────────────┤
│ Medium module │ Medium module │
├───────┬───────┼───────────────┤
│ Small │ Small │ Wide module   │
└───────┴───────┴───────────────┘
```

Rules:

- Card gap: exactly `16px` horizontally and vertically.
- Screen margin: `16px` horizontally.
- Card radius: exactly `24px`.
- Inner padding: at least `16px`; prefer `20px` to `24px`.
- Internal controls: `16px` radius or `StadiumBorder`.
- The hero module appears first in the mobile reading order.
- Small modules may use two columns when content remains readable.

Large modules carry the primary action or narrative. Smaller modules contain quick metrics, status, or navigation. Alternate visual and text-heavy blocks to reduce fatigue.

## Glass surfaces

Every primary card follows the same base recipe:

```dart
Container(
  decoration: BoxDecoration(
    color: const Color(0xff12141a).withValues(alpha: 0.6),
    borderRadius: BorderRadius.circular(24),
    border: Border.all(
      color: Colors.white.withValues(alpha: 0.05),
      width: 1,
    ),
  ),
  child: ClipRRect(
    borderRadius: BorderRadius.circular(24),
    child: BackdropFilter(
      filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: content,
      ),
    ),
  ),
)
```

Use `BackdropFilter` blur around `12`. The result should resemble clean smoked glass, not a cloudy or opaque panel.

## Motion

Motion is slow, deliberate, and physically coherent.

### Entrance

- Duration: `800ms` to `1200ms`.
- Pattern: fade plus a small upward slide.
- Stagger: `100ms` between adjacent modules.
- Maintain the content reading order.

### Ambient motion

Hero elements such as the celestial orb may breathe through small scale, opacity, or glow changes. Movement must remain subtle enough for prolonged reading.

### Press feedback

- Use `AnimatedScale` between `0.95` and `0.98`.
- Duration: approximately `150ms`.
- Pair meaningful taps with `HapticHelper.lightImpact()`.

Avoid abrupt snapping, large parallax, continuous high-frequency movement, or simultaneous animation of every surface.

## Glow and effects

- Primary CTAs may use a diffuse glow with blur near `20px`.
- Glow must follow the active theme accent.
- Never use glow as the only indication of selection or availability.
- Particle fields remain ambient and must not obscure content.
- Shadows should preserve the quiet dark-space atmosphere rather than imitate elevated Material cards.

## Components

### Cards

- Use the standard 24px glass surface.
- Keep one clear purpose per card.
- Place the primary label and action in predictable positions.
- Do not place content directly against the border.

### Buttons

- Primary buttons use Stardust Gold or the current theme's equivalent accent.
- Secondary buttons use transparent or glass treatments.
- Disabled state reduces contrast but remains readable.
- Every interactive control needs a visible pressed state.

### Navigation

- The floating navigation bar uses glass styling and a clear active state.
- Icons remain recognizable without text where labels are intentionally absent.
- Touch targets must be at least 44 logical pixels.

### Modals

- Preserve background context through controlled glass and dimming.
- Keep destructive actions visually distinct and explicitly confirmed.
- Avoid stacking multiple modals.

## Accessibility

- Preserve readable contrast for primary and secondary text.
- Support text scaling without clipping important actions.
- Provide semantic labels for icon-only controls.
- Keep touch targets at least 44 logical pixels.
- Respect reduced-motion preferences where platform support is available.
- Do not rely on glow, hue, or animation alone to communicate state.

## Nyx identity

- Name: **Nyx**.
- Visual representation: the celestial orb and related ambient light.
- Voice: calm, contemplative, direct, and wise.
- Avoid robotic phrasing, aggressive urgency, and generic self-help language.

Nyx is a reflective AI experience, not a medical or psychological professional. Product copy must not imply diagnosis or clinical treatment.

## Review checklist

Before merging a new screen or component, confirm:

- Background is near-black, not pure black.
- Cards use 24px radius, 16px gap, and at least 16px padding.
- Icons come from `phosphoricons_flutter`.
- Motion follows the 800–1200ms restrained pattern.
- Interactions include press feedback and appropriate haptics.
- Text remains readable at increased scale.
- The layout works in a narrow mobile viewport.
- Visual effects support, rather than dominate, the reflective content.

## Guiding rule

> The interface must express peace, advanced technology, and contemplation. If it resembles an aggressive B2B dashboard or a dystopian cyberpunk arcade, the design has moved away from Aether.
