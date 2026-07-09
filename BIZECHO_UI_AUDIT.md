# BizEcho AI — UI-Phase Audit Report

**Handoff for:** managing orchestrator agent
**Auditor:** Claude (Opus 4.8, 1M)
**Date:** 2026-07-09
**Scope:** all of `lib/` (greenfield, UI + navigation phase). Backend/auth/API intentionally absent — NOT in scope, do not treat as defects.
**Repo:** `c:\Newco\AI\BizEcho AI` · Flutter 3.32.8 / Dart 3.8.1 · Riverpod (Notifier) · go_router (StatefulShellRoute) · google_fonts (Inter).

---

## 0. VERDICT

**SHIP-READY for the UI phase: YES.** No blocker exists at default text scale; the app boots and renders every screen in a real browser with zero exceptions and correct visual fidelity. The work items are quality/accessibility hardening (contrast, large-text layout, one lifecycle leak) plus a backend-readiness seam to add before wiring data. None require rework.

**Top 4 to fix before backend work:** contrast (F2/F3/F8), Voice off-screen timer leak (F4), Insights grid at 1.3× (F1), repository/provider seam (F5).

---

## 1. METHODOLOGY (what was run)

| Step | Command / tool | Result |
|---|---|---|
| Static analysis | `flutter analyze` | **`No issues found! (ran in 6.2s)`** |
| Unit/widget tests | `flutter test` | **`All tests passed!`** (1 test: boots to onboarding) |
| Git baseline | `git init` + 2 commits | `928636c` scaffold/pubspec, `1ff7d61` lib/ UI (reviewable diff). Not pushed. |
| Code review | `/code-review high` (8-angle finders + verify) | folded into §5 findings |
| Security review | light manual pass (near-zero surface) | only F17 |
| Overflow harness | throwaway widget test, all screens @390×844, textScale 1.0×/1.3× | vertical overflows confirmed; horizontal = test-font artifacts (removed after run) |
| Live app | `flutter build web` (exit 0) → served → gstack headless Chromium @390×844 | 0 console errors any screen; visuals captured; horizontal overflow disproven |

**Environment note:** `flutter build web` succeeds. Web release build fetches **CanvasKit and Inter from `gstatic.com` at runtime** (default). Headless CanvasKit screenshots required enabling Flutter's semantics DOM to read real bounding-rects; live pixel captures were obtained for Home/Reviews/Schedule/Insights/Voice-idle.

---

## 2. SPEC FIDELITY

| Requirement | Status | Evidence |
|---|---|---|
| Primary teal `#00BFA5` exact | ✅ | `AppColors.primary` [app_colors.dart:11](lib/theme/app_colors.dart#L11) |
| Sage accents | ✅ | `sage #8FB39B` [app_colors.dart:17](lib/theme/app_colors.dart#L17) |
| Soft navy text | ✅ | `textPrimary #2A3B4C` [app_colors.dart:26](lib/theme/app_colors.dart#L26) |
| Warm white/cream bg | ✅ | `background #FBF9F5` [app_colors.dart:21](lib/theme/app_colors.dart#L21) |
| Inter via google_fonts | ✅ (runtime-fetched — F17) | [app_text_styles.dart:10](lib/theme/app_text_styles.dart#L10), [app_theme.dart:28](lib/theme/app_theme.dart#L28) |
| Bottom nav order Home\|Voice\|Reviews\|Schedule\|Insights | ✅ | [bottom_nav.dart:32-59](lib/widgets/bottom_nav.dart#L32-L59) ↔ [app_router.dart:23-64](lib/routing/app_router.dart#L23-L64); verified in live render |
| Voice = hero treatment | ✅ | `isHero` [bottom_nav.dart:141-194](lib/widgets/bottom_nav.dart#L141) — lifted teal circle confirmed in-browser |
| Onboarding (3 slides) | ✅ | [onboarding_screen.dart:30-67](lib/screens/onboarding/onboarding_screen.dart#L30) |
| Home / Voice hero / Reviews / Schedule / Insights present | ✅ | all render live, correct content |
| Calm / generous spacing / altitude | ✅ | 20–24px page padding, 18–26 radii, soft shadows; "Calm meets Stripe" achieved |

**Spec fidelity: 10/10 PASS.**

---

## 3. RUNTIME BEHAVIOR

**Exceptions/crashes:** none. Live Chromium walk = **0 console errors/exceptions** on all six screen groups; widget harness pumped every Voice stage (idle→recording→generating→result), Reviews filters, Insights toggle with no thrown exceptions.

**Layout — confirmed real (vertical overflow, large-text only unless noted):**
- **Insights stat grid** overflows bottom at **1.3× text scale** (13–47px across the 4 cards). Fine at default scale (verified in-browser). Fixed `childAspectRatio: 1.55` + two `Spacer()`s → cell height cannot grow. [insights_screen.dart:100-106](lib/screens/insights/insights_screen.dart#L100). → **F1**
- **Onboarding slide** overflows bottom ~36px at **1.3×** (fixed 260px illustration + `Spacer`s). [onboarding_screen.dart:168-249](lib/screens/onboarding/onboarding_screen.dart#L168). → **F11**
- **Reach-chart peak bar label** ~4px bottom at 1.3×. [insights_screen.dart:211](lib/screens/insights/insights_screen.dart#L211). → **F18**
- **Onboarding floating chips** clipped by `Stack` default `Clip.hardEdge` (chips at `Alignment(±1.15…)` in a 260px box), all scales. [onboarding_screen.dart:218](lib/screens/onboarding/onboarding_screen.dart#L218). → **F12**
- **Voice timer/animation** keep running off-screen (jank/battery, not visual). → **F4**

**Layout — DISPROVEN (do not chase):** the overflow harness reported large **horizontal** overflows (Home 39px, Reviews 91px, Voice 124px). These are **`flutter test` fallback-font artifacts** (Inter isn't bundled; the substitute font is wider). Proof: Reviews overflowed 91px at 1.0× but **0px at 1.3×** (real text overflow is monotonic in scale), and the **live browser shows `maxRight = 390px` (exact viewport) on every screen** with no visible clipping. All horizontal Rows use `Expanded`/`Spacer`/horizontal-scroll correctly. **No horizontal overflow exists.**

---

## 4. ACCESSIBILITY

| Check | Status | Detail |
|---|---|---|
| Contrast ≥ WCAG AA | ❌ FAIL | 3 systemic failures below; math in Appendix A |
| Tap targets ≥ 48×48 dp | ❌ FAIL | multiple 34–46dp interactive controls (F10) |
| Semantics on icon-only controls | ❌ FAIL | close/edit/bell buttons unlabeled (F9) |
| Behavior at 1.3× text scale | ❌ FAIL | Insights grid + onboarding overflow (F1/F11) |
| Calm motion | ✅ PASS | 200–380ms easeOut; subtle pulse/waveform |

**Worst contrast ratios (all fail AA 4.5:1 for normal text):**
- `textMuted #A0AAB5` on cream `#FBF9F5` = **2.24:1** (on white cards 2.36:1). Drives `AppText.caption` → nav labels, timestamps, stat labels, "128 reviews". [app_colors.dart:28](lib/theme/app_colors.dart#L28) / [app_text_styles.dart:62-67](lib/theme/app_text_styles.dart#L62). **Visible in live render** (inactive nav labels read as faint gray). → **F2**
- White on teal button = **2.33:1** on `#00BFA5`; **1.86:1** at gradient start `#23D5B8`. Every primary CTA label. [primary_button.dart:56](lib/widgets/primary_button.dart#L56) / [app_colors.dart:47-51](lib/theme/app_colors.dart#L47). 16px bold is NOT "large text" (threshold 18.66px bold) → 4.5:1 required. → **F3**
- `textSecondary #6B7A8A` on cream = **4.18:1** (just under 4.5). All body copy. [app_colors.dart:27](lib/theme/app_colors.dart#L27) / [app_text_styles.dart:41-46](lib/theme/app_text_styles.dart#L41). → **F8**

---

## 5. FINDINGS (severity-ordered; stable IDs)

| ID | Sev | file:line | Problem | Why it matters | Suggested fix | Tag |
|---|---|---|---|---|---|---|
| **F1** | High | [insights_screen.dart:100](lib/screens/insights/insights_screen.dart#L100) | `_StatGrid` fixed `childAspectRatio:1.55` + 2 `Spacer`s overflow bottom at 1.3× | Clipping for large-text (a11y) users; fine at default | Use `SliverGridDelegate…(mainAxisExtent:)` or drop Spacers + let cells size to content; re-test 1.3× | local |
| **F2** | High | [app_colors.dart:28](lib/theme/app_colors.dart#L28) | `textMuted` caption 2.24:1 — fails AA | Timestamps, nav labels, captions app-wide barely legible | Darken to ~`#5A6672` (≥4.5:1); re-check on white + cream | local/a11y |
| **F3** | High | [primary_button.dart:56](lib/widgets/primary_button.dart#L56) | White-on-teal label 1.86–2.33:1 | Every primary CTA fails AA | Darker label or darker teal on text-bearing surfaces; brand teal fixed → decide w/ design | local/a11y |
| **F4** | High | [voice_controller.dart:43](lib/screens/voice/voice_controller.dart#L43),[:64](lib/screens/voice/voice_controller.dart#L64) | Recording `Timer.periodic` + repeating `AnimationController` never stop when leaving Voice tab (StatefulShellRoute keeps it mounted) | Unbounded counter, CPU/battery burn off-screen | Pause on route-inactive/`deactivate`; `autoDispose` provider; gate anim on stage | local |
| **F5** | Medium | home/reviews/schedule/insights screens | Screens read static `Demo.*` directly — no repository/provider seam; filter/group logic lives in widgets | Backend swap → per-screen rewrite to `AsyncValue` | Add Riverpod repo providers returning `Demo` now; point screens at them | local/arch |
| **F6** | Medium | [voice_screen.dart:15-37](lib/screens/voice/voice_screen.dart#L15) | Mock captions/hashtags `const` in view; `VoiceState` has no result payload, no `error` stage | The one good flow can't accept real AI output/failures | Move output into `VoiceState`; add `error` stage + loading fields | local/arch |
| **F7** | Medium | [insights_screen.dart:33](lib/screens/insights/insights_screen.dart#L33),[:167](lib/screens/insights/insights_screen.dart#L167) | Week/Month toggle is cosmetic — data hardcoded ("Reach this week", 3,240), never changes | Reads as broken to a tester | Swap datasets per period, or remove toggle this phase | local |
| **F8** | Medium | [app_colors.dart:27](lib/theme/app_colors.dart#L27) | `textSecondary` body 4.18:1 — just under AA | All body copy marginally fails | Darken to ~`#54606E` | local/a11y |
| **F9** | Medium | [voice_screen.dart:350](lib/screens/voice/voice_screen.dart#L350); [reviews_screen.dart:332](lib/screens/reviews/reviews_screen.dart#L332); [home_screen.dart:95](lib/screens/home/home_screen.dart#L95) | Icon-only buttons lack `Semantics`; home bell looks tappable but is inert | Screen readers announce nothing | `Semantics(label:)` / `IconButton(tooltip:)`; make bell a real control or mark decorative | local/a11y |
| **F10** | Medium | [reviews_screen.dart:167](lib/screens/reviews/reviews_screen.dart#L167); [insights_screen.dart:73](lib/screens/insights/insights_screen.dart#L73); [voice_screen.dart:371](lib/screens/voice/voice_screen.dart#L371) | Chips/toggles 34–38dp tall — below 48dp | Hard-to-hit targets; a11y | Pad hit area to ≥48 (`InkWell`+`BoxConstraints`) | local/a11y |
| **F11** | Low | [onboarding_screen.dart:172](lib/screens/onboarding/onboarding_screen.dart#L172) | Slide overflows bottom ~36px at 1.3× | Large-text users clip | Wrap in scroll view / shrink 260px illustration responsively | local |
| **F12** | Low | [onboarding_screen.dart:218](lib/screens/onboarding/onboarding_screen.dart#L218) | Floating chips clipped by `Stack` hardEdge | Decorative chips cut off (all scales) | `clipBehavior: Clip.none` on the Stack | local |
| **F13** | Low | [onboarding_screen.dart:113](lib/screens/onboarding/onboarding_screen.dart#L113) | Empty-string "Skip" button still tappable on last slide | Invisible active control top-right | `Visibility`/`Offstage` when `_isLast` | local |
| **F14** | Low | [insights_screen.dart:152](lib/screens/insights/insights_screen.dart#L152) | `indexWhere(d.height == 1.0)` float equality | Any computed peak → −1 → no highlight, silent | argmax over max height | local |
| **F15** | Low | [home_screen.dart:14](lib/screens/home/home_screen.dart#L14); [schedule_screen.dart:106](lib/screens/schedule/schedule_screen.dart#L106) | `DateTime.now()` in `build`; `Duration(days:)` DST drift; `isToday` ignores year | Not testable/injectable; edge-date wrongness | Inject `clockProvider` | local |
| **F16** | Low | [review.dart:20](lib/models/review.dart#L20); [scheduled_post.dart:31-32](lib/models/scheduled_post.dart#L31) | Times stored as display strings, not `DateTime`; grouping keys off the string | Backend returns timestamps → model+consumer rewrite | Add `DateTime` fields + format helpers | local/arch |
| **F17** | Low | [app_text_styles.dart:10](lib/theme/app_text_styles.dart#L10) + build config | Inter **and** CanvasKit fetched from `gstatic.com` at runtime | Offline = broken first load; Google request (privacy); first-frame FOUT | `flutter build web --no-web-resources-cdn` + bundle Inter as pubspec asset | security |
| **F18** | Low | [insights_screen.dart:211](lib/screens/insights/insights_screen.dart#L211) | Reach-chart peak label ~4px bottom overflow at 1.3× | Minor clip | Give the bar column a little more height headroom | local |
| **F19** | Nit | home/insights screens | "tinted icon box" dup ~8×, pill-selector ~3× ([reviews:143](lib/screens/reviews/reviews_screen.dart#L143)/[voice:360](lib/screens/voice/voice_screen.dart#L360)/[insights:53](lib/screens/insights/insights_screen.dart#L53)), compact gradient button ~3× | Style drift; multi-site edits | Extract `TintedIconBox`, `PillTabs`, compact `PrimaryButton` variant | local |
| **F20** | Nit | [insights_screen.dart:37](lib/screens/insights/insights_screen.dart#L37),[:97](lib/screens/insights/insights_screen.dart#L97) | Missing `const` (`_StatGrid`, `maxHeight`) | Trivial rebuild cost | Add `const` ctor + literals | local |

**Security posture:** effectively nil surface — no auth, no storage, no network I/O, no untrusted input rendered, no secrets in repo, `build/` gitignored. Only **F17** (runtime CDN dependency). Clean for this phase.

---

## 6. ARCHITECTURE / BACKEND-READINESS

**Strengths:** clean layering (`theme/ models/ widgets/ screens/ data/ routing/`), Riverpod `Notifier`, go_router `StatefulShellRoute.indexedStack` with per-tab state, small consistent widgets, immutable models. Good foundation — the backend can be added without a rewrite **if** the seam below is added first.

**Risks (ranked):**
1. **No data seam (F5).** Four screens bind `Demo.*` synchronously; business logic (Reviews filter [reviews_screen.dart:23-32](lib/screens/reviews/reviews_screen.dart#L23), Schedule grouping [schedule_screen.dart:14-20](lib/screens/schedule/schedule_screen.dart#L14)) lives inside widgets. Wrapping `Demo` behind repo providers **now** converts the eventual Supabase/Firebase swap from a per-screen rewrite into a data-layer change.
2. **Voice half-wired (F6).** Correct controller placement, but `VoiceState` carries no captions/hashtags and has **no error stage** — real Grok/OpenAI generation and failures have nowhere to live.
3. **Models shaped for the mock (F16).** Display strings ("5h ago", "Fri 11 Jul") not `DateTime`; grouping keys off the string. Real timestamps force coordinated model+widget edits.
4. **No async/loading/empty/error states** anywhere yet (expected now); every list screen will need `AsyncValue` handling when data goes remote.
5. **Runtime CDN coupling (F17).** Decouple from `gstatic.com` before any offline/privacy requirement.

---

## 7. PRIORITIZED WORK PACKAGES (for dispatch)

**WP-A · Accessibility contrast pass (High).** F2, F3, F8. Darken `textMuted`→~`#5A6672`, `textSecondary`→~`#54606E`; resolve teal-button label contrast with design. *Accept:* all body/caption/CTA text ≥4.5:1 (or ≥3:1 documented for large text). Highest user-facing impact — hits every screen at default scale.

**WP-B · Large-text layout (High/Low).** F1, F11, F18. Make Insights grid + onboarding content-sized; re-run at 1.3×. *Accept:* no overflow at textScale 1.3× on any screen.

**WP-C · Voice lifecycle (High).** F4. Stop timer + animation when Voice tab inactive. *Accept:* switching tabs mid-recording halts the timer/CPU.

**WP-D · Backend seam (Medium).** F5, F6, F16. Introduce repository providers over `Demo`; move Voice output into `VoiceState` + add `error` stage; add `DateTime` model fields. *Accept:* screens depend on providers, not `Demo.*`; Voice can render an injected result + error.

**WP-E · A11y controls + polish (Medium).** F7, F9, F10, F13. Semantics labels, ≥48dp targets, make Week/Month toggle functional (or remove), hide empty Skip. *Accept:* screen-reader labels present; targets ≥48dp.

**WP-F · Robustness/cleanup (Low/Nit).** F12, F14, F15, F17, F19, F20. Stack clip, argmax, clock provider, bundle Inter/CanvasKit, extract shared widgets.

---

## 8. VERIFICATION ARTIFACTS

- **Git:** `928636c` (scaffold/pubspec) + `1ff7d61` (lib/ UI). Clean tree. **Not pushed.**
- **Tests:** `flutter analyze` clean · `flutter test` green (throwaway overflow harness added, used, removed).
- **Live captures** (release web, 390×844): Home, Reviews, Schedule, Insights, Voice-idle — all render correctly, 0 console errors. Voice recording/result states verified via widget harness + code read (synthetic canvas taps did not drive the gesture arena live).
- **Tooling installed for QA:** `bun` (`~/.bun`) + gstack browse binary. Local dev tooling; removable on request.

---

## 9. OPEN ITEMS / HANDOFF NOTES

1. **`/code-review ultra` is PENDING** — user-triggered + billed; the auditor cannot launch it. When run, its findings should be merged into §5 tagged `[ultra]`.
2. **Voice recording→generating→result** not driven in the live browser (Flutter gesture arena ignored synthetic pointer events). Exercised exception-free in the widget harness; a human/manual tap-through is the only unverified live path.
3. **Do not re-file horizontal overflows** — disproven (§3). Only vertical/large-text overflows are real.
4. All fixes are **proposed, not applied** (audit-only). No `lib/` code was modified. This report file (`BIZECHO_UI_AUDIT.md`) is the only added artifact and is untracked.

---

## Appendix A — Contrast math (sRGB relative luminance, WCAG 2.x)

| Foreground | Background | Ratio | AA normal (4.5) | AA large (3.0) |
|---|---|---|---|---|
| white `#FFFFFF` | teal `#00BFA5` | 2.33:1 | ✗ | ✗ |
| white `#FFFFFF` | gradient start `#23D5B8` | 1.86:1 | ✗ | ✗ |
| `textMuted #A0AAB5` | cream `#FBF9F5` | 2.24:1 | ✗ | ✗ |
| `textMuted #A0AAB5` | white `#FFFFFF` | 2.36:1 | ✗ | ✗ |
| `textSecondary #6B7A8A` | cream `#FBF9F5` | 4.18:1 | ✗ | ✓ |
| `textPrimary #2A3B4C` | cream `#FBF9F5` | 10.9:1 | ✓ | ✓ |

## Appendix B — Overflow harness (390×844, textScaler)

Vertical (trustworthy): Insights ~1px@1.0× (imperceptible) / 13–47px@1.3×; Onboarding 36px@1.3×; Reach label 4px@1.3×.
Horizontal (artifacts, disproven live): Home 39/115, Reviews 91→0 (non-monotonic ⇒ artifact), Voice 124/244, Schedule 37 — none reproduce with real Inter (`maxRight = 390` on every screen in-browser).
