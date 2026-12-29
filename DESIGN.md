---
version: alpha
name: umDeutsch
description: A light, tactile Android interface for learning German in short sessions.
colors:
  bg-base: "#FFFCF3"
  bg-surface: "#FFFFFF"
  bg-raised: "#FFF4CC"
  bg-sunken: "#F1F3ED"
  text-primary: "#142D37"
  text-secondary: "#35544D"
  text-muted: "#526A62"
  border-subtle: "#D2DDD5"
  border-control: "#657D73"
  primary: "#0E6D4D"
  action-hover: "#0A5E43"
  action-overlay: "#3E8A71"
  action-pressed: "#084D39"
  action-on-primary: "#FFFFFF"
  action-secondary: "#FFFFFF"
  action-secondary-hover: "#F0F6EF"
  action-secondary-pressed: "#E3EDE4"
  action-on-secondary: "#124C42"
  action-link: "#124C42"
  action-focus: "#124C42"
  action-disabled: "#E1E7DF"
  action-on-disabled: "#667B71"
  state-selected-bg: "#FFD45A"
  state-selected-border: "#124C42"
  state-selected-text: "#142D37"
  feedback-success-bg: "#187443"
  feedback-success-text: "#FFFFFF"
  feedback-error-bg: "#B8382F"
  feedback-error-text: "#FFFFFF"
  feedback-warning-bg: "#FF8000"
  feedback-warning-text: "#142D37"
  feedback-info-bg: "#215EA1"
  feedback-info-text: "#FFFFFF"
  progress-track: "#DCE6DC"
  progress-fill: "#168350"
  accent-reward: "#FFD45A"
  accent-on-reward: "#142D37"
  feedback-error-foreground: "#B8382F"
  feedback-error-edge: "#890900"
  feedback-warning-foreground: "#A6500A"
  progress-gradient-start: "#0BA86A"
  brand-sunshine: "#FFE27B"
typography:
  display:
    fontFamily: Manrope
    fontSize: 32px
    fontWeight: 800
    lineHeight: 40px
  page-heading:
    fontFamily: Manrope
    fontSize: 28px
    fontWeight: 800
    lineHeight: 36px
  section-heading:
    fontFamily: Manrope
    fontSize: 22px
    fontWeight: 700
    lineHeight: 28px
  card-heading:
    fontFamily: Manrope
    fontSize: 18px
    fontWeight: 700
    lineHeight: 24px
  feedback-heading:
    fontFamily: Manrope
    fontSize: 20px
    fontWeight: 800
    lineHeight: 24px
  lesson-word:
    fontFamily: Atkinson Hyperlegible Next
    fontSize: 24px
    fontWeight: 500
    lineHeight: 32px
  lesson-prompt:
    fontFamily: Atkinson Hyperlegible Next
    fontSize: 20px
    fontWeight: 500
    lineHeight: 28px
  body:
    fontFamily: Atkinson Hyperlegible Next
    fontSize: 16px
    fontWeight: 400
    lineHeight: 24px
  button:
    fontFamily: Atkinson Hyperlegible Next
    fontSize: 16px
    fontWeight: 500
    lineHeight: 22px
  label:
    fontFamily: Atkinson Hyperlegible Next
    fontSize: 14px
    fontWeight: 600
    lineHeight: 20px
  helper:
    fontFamily: Atkinson Hyperlegible Next
    fontSize: 14px
    fontWeight: 400
    lineHeight: 20px
  metadata:
    fontFamily: Atkinson Hyperlegible Next
    fontSize: 12px
    fontWeight: 400
    lineHeight: 18px
rounded:
  control: 12px
  card: 16px
  progress: 7px
  tooltip: 8px
  circular-control: 24px
spacing:
  space-4: 4px
  space-8: 8px
  space-12: 12px
  space-16: 16px
  space-20: 20px
  space-24: 24px
  space-32: 32px
  space-40: 40px
  space-48: 48px
components:
  row-divider:
    backgroundColor: "{colors.border-subtle}"
  control-outline:
    backgroundColor: "{colors.border-control}"
  selection-outline:
    backgroundColor: "{colors.state-selected-border}"
  error-button-edge:
    backgroundColor: "{colors.feedback-error-edge}"
  screen:
    backgroundColor: "{colors.bg-base}"
    textColor: "{colors.text-primary}"
    padding: "{spacing.space-20}"
    typography: "{typography.body}"
  launch-surface:
    backgroundColor: "{colors.brand-sunshine}"
    textColor: "{colors.action-on-secondary}"
    typography: "{typography.helper}"
  review-card:
    backgroundColor: "{colors.bg-surface}"
    textColor: "{colors.text-secondary}"
    rounded: "{rounded.card}"
  search-field:
    backgroundColor: "{colors.bg-sunken}"
    textColor: "{colors.text-muted}"
    rounded: "{rounded.control}"
  reward:
    backgroundColor: "{colors.accent-reward}"
    textColor: "{colors.accent-on-reward}"
  almost-feedback:
    backgroundColor: "{colors.bg-surface}"
    textColor: "{colors.feedback-warning-foreground}"
  info-banner:
    backgroundColor: "{colors.feedback-info-bg}"
    textColor: "{colors.feedback-info-text}"
  progress-bar:
    backgroundColor: "{colors.progress-track}"
    rounded: "{rounded.progress}"
  progress-fill:
    backgroundColor: "{colors.progress-fill}"
  primary-button:
    backgroundColor: "{colors.primary}"
    textColor: "{colors.action-on-primary}"
    typography: "{typography.button}"
    rounded: "{rounded.control}"
  secondary-button:
    backgroundColor: "{colors.action-secondary}"
    textColor: "{colors.action-on-secondary}"
    typography: "{typography.button}"
    rounded: "{rounded.control}"
  destructive-button:
    backgroundColor: "{colors.feedback-error-bg}"
    textColor: "{colors.feedback-error-text}"
    typography: "{typography.button}"
    rounded: "{rounded.control}"
  audio-control:
    backgroundColor: "{colors.primary}"
    textColor: "{colors.action-on-primary}"
    rounded: "{rounded.circular-control}"
  selected-option:
    backgroundColor: "{colors.state-selected-bg}"
    textColor: "{colors.state-selected-text}"
    typography: "{typography.button}"
  correct-option:
    backgroundColor: "{colors.feedback-success-bg}"
    textColor: "{colors.feedback-success-text}"
    typography: "{typography.button}"
  incorrect-option:
    backgroundColor: "{colors.feedback-error-bg}"
    textColor: "{colors.feedback-error-text}"
    typography: "{typography.button}"
  almost-button:
    backgroundColor: "{colors.feedback-warning-bg}"
    textColor: "{colors.feedback-warning-text}"
    typography: "{typography.button}"
  raised-surface:
    backgroundColor: "{colors.bg-raised}"
  primary-button-hover:
    backgroundColor: "{colors.action-hover}"
    textColor: "{colors.action-on-primary}"
  primary-button-edge:
    backgroundColor: "{colors.action-pressed}"
  secondary-button-hover:
    backgroundColor: "{colors.action-secondary-hover}"
    textColor: "{colors.action-on-secondary}"
  secondary-button-pressed:
    backgroundColor: "{colors.action-secondary-pressed}"
    textColor: "{colors.action-on-secondary}"
  ghost-action:
    textColor: "{colors.action-link}"
  focus-ring:
    backgroundColor: "{colors.action-focus}"
  disabled-control-surface:
    backgroundColor: "{colors.action-disabled}"
  disabled-control-label:
    textColor: "{colors.action-on-disabled}"
  error-foreground:
    textColor: "{colors.feedback-error-foreground}"
  progress-fill-leading-stop:
    backgroundColor: "{colors.progress-gradient-start}"
  tooltip:
    backgroundColor: "{colors.text-primary}"
    textColor: "{colors.bg-surface}"
    rounded: "{rounded.tooltip}"
---

# DESIGN.md

## Overview

Use a light cream canvas, dark readable text and tactile controls with visible lower edges. Keep the next action obvious, the German phrase or question prominent, and instructions quieter. Use the parrot for launch, welcome, Profile and brief feedback or results. Use the visual wordmark `ümDeutsch` where branded; the product name is umDeutsch. The current product uses the light palette only.

## Colors

- Use `bg-base` for the app, white `bg-surface` for cards, `bg-raised` for warm raised surfaces, and `bg-sunken` for recessed inputs or neutral metrics.
- Green is the primary action and confirmed success. Primary button faces use `primary`, with `action-pressed` at the lower edge and a lighter green `action-overlay` for splash feedback. Use the overlay at 20% for hover/pressed feedback and 35% for the ripple splash. Secondary buttons use the white secondary surface, darker text and control outline. The ghost action is borderless. Disabled uses the disabled pair; focus uses the pine focus color.
- Name fields use the sunken surface with a neutral control outline and a 3 dp lower edge. The lower edge uses primary green for valid input and the error foreground for invalid input; keep the initial, untouched field neutral.
- Yellow is selection and normal XP rewards, not warning. Use orange (#FF8000) for Almost, correction progress, the current roadmap marker and the low-XP metric. Use red for incorrect/destructive states and blue for information. Pair semantic color with words and symbols.
- Grammar cards use a bold, prominent heading and quieter explanatory body text, with clear spacing between them.
- Answer options are white by default, yellow with a dark outline and filled radio indicator when selected, solid semantic green/red with white text after checking. Keep unsubmitted choices visually distinct from feedback.
- Feedback panels have a white base with **12% semantic color tint** (success, error or warning) over it; do not use the raised-yellow surface as the Almost panel. Titles use the respective dark semantic color and explanatory copy uses primary text. The attached button is opaque. Other UI colors are opaque.
- The 14 dp progress track is rounded at 7 dp. Lesson fill runs horizontally from `progress-gradient-start` (#0BA86A) to `primary` (#0E6D4D); retain `progress-fill` (#168350) as the solid progress role. Correction uses the warning orange fill without changing the track geometry.

- The brand artwork palette is distinct from UI roles: sunshine `brand-sunshine` (`#FFE27B`), parrot green `#0DB777`, breast green `#48D394`, pine `#124C42`, scarlet `#EF4B37`, deep red `#B8382F`, cheek gold `#FFD45A`, cream `#FFF9E6`, ink `#142D37`. Preserve the artwork rather than inventing per-screen recolors.

## Typography

Use Manrope for headings and Atkinson Hyperlegible Next for body, prompts, vocabulary, controls and supporting text. Both families have free open-font licensing and German glyph coverage. Use the twelve styles above, with distinct heading, helper and metadata sizes. Treat px as logical pixels at default scale. Divide line height by font size for Flutter's height multiplier; respect system text scaling.

## Layout

- Use the 4, 8, 12, 16, 20, 24, 32, 40 and 48 dp spacing scale. Start with 20 dp side insets; content width is 280 dp at 320 and 350 dp at 390. Let content wrap and grow.
- Primary screens use the white `bg-surface` 60 dp shared top bar and 80 dp bottom navigation. Left-align the learner name immediately beside the course flag with a 12 dp gap in the available flexible slot, one line with ellipsis at narrow widths; keep streak and XP on the right and do not repeat the name in Home content. The player uses a 72 dp header and bottom actions; the 844 dp reference height is a test viewport, not a fixed app height. Respect safe areas, keyboard insets and scrollable content.
- Main buttons and input surfaces are at least 48 dp high; answer options start at 56 dp and grow with text. Vocabulary rows have a 64 dp minimum with a 48 dp pronunciation target. Word tiles have a 32 dp minimum visible surface, 10 dp horizontal and 6 dp vertical padding, and a 44 dp minimum target. Use 12 dp control rounding, 16 dp card rounding and content-hugging layouts.
- Use official [Phosphor](https://github.com/phosphor-icons/core) Regular/Fill interface icons ([MIT](https://github.com/phosphor-icons/core/blob/main/LICENSE)), [OpenMoji](https://github.com/hfg-gmuend/openmoji) color SVG vocabulary illustrations ([CC BY-SA 4.0](https://creativecommons.org/licenses/by-sa/4.0/)), the approved front-facing and full-body parrot, and [flag-icons](https://github.com/lipis/flag-icons) German/UK 4:3 SVGs ([MIT](https://github.com/lipis/flag-icons/blob/main/LICENSE)). Rectangular flags are 32 × 24 dp, without shadow. The header flag identifies the course, not the interface locale; Settings flags identify the locale.
- Retain third-party copyright and license notices with distributed assets. Credit OpenMoji by name with its source and license links in accessible app credits, indicate any artwork changes, and distribute adapted OpenMoji artwork under CC BY-SA 4.0. Use the official source SVGs, not system emoji substitutions.
- Center actual artwork rather than only its container. Aim for 48 × 48 dp interactive areas where appropriate; do not overlap targets. Maintain accessible names, focus, color-independent state and readable contrast. The compact roadmap replay control, word tiles and translation/answer chips use at least 44 × 44 dp interactive targets while retaining their compact visible surfaces.

## Components

The token recipes above describe shared families, variants and visual subparts, not independent widgets. Reuse the same family across destinations; define missing reusable widgets at the shared layer rather than duplicating bespoke controls.

| Shared family | Implementation rule |
| --- | --- |
| top-bar, bottom-navigation, nav-item, app-bar | Four destinations: Home, Practice, Words, Profile. Each item keeps its current-locale label and reveals the other-language label on hold, hover or accessible focus: English UI shows Startseite, Üben, Wörter and Profil; German UI shows Home, Practice, Words and Profile. Profile is the icon-only front-facing mascot (48 dp art inside a 64 dp `brand-sunshine` circle). Use a compact, anchored 8 dp-rounded tooltip with clear vertical separation from the tab. Settings use a Back bar. Top bar shows the course flag and learner name on the left, streak and XP on the right; the shared Streak header control has a minimum 48 × 48 dp interactive target. |
| button, icon-button, icon-button-flat, answer-option | Primary advances, secondary defers, ghost is borderless, critical handles errors and warning indicates recovery. Use one shared icon-button family with tactile and flat variants. Preserve tactile edges and press movement without layout shifts. Support focus, pressed, disabled, loading and submitted states. |
| onboarding-welcome-copy, form-input, text-field, button | Reuse responsive welcome copy and the shared FormInput for first-run welcome and Settings edit, composing linked TextField and Button variants. Accept a trimmed, nonblank name; use localized labels and disabled primary action while invalid. Keep untouched input neutral, then show green valid or red invalid status on its lower edge. |
| home-course-summary, home-course-progress, home-lesson-step, roadmap-marker | Use a straight labeled lesson path. Completed is green with a check/replay action; current is orange with a centered yellow dot; locked is muted with a lock. One prominent start/resume action and no redundant lesson number or badge. |
| review-card, practice-activity | One mixed-round entry followed by compact activity rows. Disable missed review when the queue is empty. Direct a first-use learner to Home to start learning. |
| lesson-header, progress-bar, exercise-prompt, lesson-passage, reading-block, grammar-block | Reuse teaching and player shell for Lesson and Practice. Use the correction header and orange bar with resolved/total counts. Include close/back and exit confirmation. |
| text-field, vocabulary-choice, visual-word-translation, word-bank-translation, word-tile | Disable Check answer until complete. Article selection and picture-to-article+noun use a large centered OpenMoji illustration and explicit cue. Available and placed tiles retain the same visual treatment; used bank slots are muted. Tap or drag, reorder and remove tokens with unique IDs. |
| exercise-feedback, lesson-result, result-metric | Correct, Almost and Not quite specify the feedback and next action. Use a full-page result with friendly mascot and first-try score. Lesson includes earned XP; Practice reports reviewed/scored questions and skips. Normal XP metric is yellow; low XP is orange. Keep Continue at the bottom. |
| vocabulary-row, tappable-word, tooltip, translation-sheet | One pronunciation target; first eligible word tap opens an anchored short meaning, second opens the full sheet. Handle unavailable translations without fabricating a meaning; dismiss on outside tap, Close or Back and restore focus. |
| audio-control, listening-prompt, speech-waveform | Reuse the shared tactile icon-button treatment for a 48 dp circular speaker control. Show SpeakerLow at rest and briefly use SpeakerHigh while pressed, returning to SpeakerLow on release; do not retain a selected or playing visual state. Where present, the full waveform is the only playback control. Keep the outer listening card border with 12 dp padding; the 116 × 48 dp waveform is bare and stroke-free, with eleven 4 dp bars, 4 dp gaps, gray `border-control` when idle and green `progress-fill` when playing. Include a short Tap cue and the static prompt. |
| stat-card, language-selector, immersion-dialog | Show actual learner progress, streak and word count; use the 24 × 24 dp official color [OpenMoji Pen, 1F58A](https://github.com/hfg-gmuend/openmoji/blob/master/color/svg/1F58A.svg) for the learned-words metric across Profile variants. Use clear selected indicator and yellow fill. Display one reversible confirmation per deliberate English switch request. |
| StreakDay, StreakWeek, StreakSummary | Show seven dated days. Distinguish completed (green check), missed (red cross and outline), Today completed/pending, and upcoming. No streak freeze or protected day in current scope. |
| screen-state, vocabulary-row-skeleton, page-recovery | First-use, caught-up/cleared, no results, loading, recoverable and nonrecoverable errors have distinct messages and useful actions. Lost internet is a blocking unboxed full-screen recovery, not an offline course or an isolated modal. |

## Interaction states

### Learning and recovery

Home opens a lesson's teaching, guided practice, four assessment types (MCQ, written response, listening and sentence construction), mandatory end corrections when eligible mistakes exist, then results. Home completion opens Practice. Practice includes missed questions, articles and pictures, German reading with English answers, English reading with German answers, short written English-to-German translation and mixed rounds. Use both word-bank directions and one shared player.

Wrong answers wait until the end; Almost allows one guided retry without revealing the answer. Keep unresolved misses in correction until correct. Retain first-attempt accuracy through repairs. Lesson results show XP and first-try score; practice results show reviewed/scored questions, not a separate XP policy. The shared Streak credits meaningful learning activity once per local day; passive browsing and audio replay do not count.

Present listening only when the audio is ready and autoplay on entry. On a listening waveform, tap stops or replays the same audio. “Can’t listen now” is a borderless action. Genuine audio failure or deliberate skip advances without penalty or a separate audio error screen; skipped items are excluded from first-try scoring and correction. If playback becomes ineligible during correction, remove the pending item from the queue and eligible score denominator so the learner can finish. A general connection outage blocks learning and Retry checks reconnection before restoring the suspended route and draft.

### Vocabulary and language

Words searches learned terms only, newest first, in German or English. Load more appends results without resetting scroll. Clear restores the list; Retry preserves the query. Show nouns with articles (der Apfel, die Straße, das Buch); verbs and adjectives have no artificial articles. Preserve natural inflections in sentences. Store long compounds intact and use language-aware breaks only in presentation; never clip or force arbitrary font shrinking.

Inline lookup uses 16 dp regular text with a dotted underline; translation-only chips use 16 dp semibold (14 dp compact), no dotted underline and a soft green selected tone; keep adjacent interactive chip targets at least 44 × 44 dp without overlap. Answer-choice chips also have no dotted underline. Reuse the tappable-word family with separate group/text properties. Allow lookup according to the question's assistance policy, not in a test that requires unaided answers. Holding a meaningful interface label reveals the other language; normal taps retain their action. Do not translate standalone metrics or reveal an answer. Provide focus and pointer equivalents where relevant.

After the third distinct completed lesson, switch the whole interface to German once and show the short immersion notice. Keep full natural labels, including Startseite, Üben and Wörter. Return through parrot → Profil → Einstellungen → Sprache → English. Alternate “Noch ein bisschen Deutsch?” and “Bitte, bitte! Bleib noch ein bisschen bei Deutsch.” across deliberate switch-back openings, using one bilingual confirmation at a time. “Deutsch behalten” dismisses; “Zu Englisch wechseln” immediately applies English and opens Settings. Selecting Deutsch from English applies German directly.

### Launch, transitions and loading

Every mobile flow must cover the native launch appearance, navigation transitions, and any loading or recovery state it can actually encounter.

- The Android system splash is the brief native launch surface: `brand-sunshine` (#FFE27B) with a centered, mask-safe full-body parrot; do not rely on it for custom wordmark or subtitle text. The launcher icon uses the front-facing parrot with separate legacy and adaptive padding. Figma also defines a separate app-owned branded startup frame for 390 dp and 320 dp layouts: full-body parrot, visual wordmark `ümDeutsch` (Manrope ExtraBold, 32/40), and “Learn the article with every noun.” (Atkinson Hyperlegible Next, 14/20), centered on the same sunshine background. Keep 24 dp between the mascot and wordmark group and 8 dp between the wordmark and tip. Show this frame only while real startup initialization is underway; bypass it when the destination is ready. It is not onboarding: do not add a forced timer, spinner, separate splash route, or splash during ordinary navigation.
- First run opens a separate welcome/overview screen with the full parrot and required display name. Disable Get started until the trimmed name is nonblank; no skip, account, placement test or extra questions. Start every learner at A1; persist completion locally and never repeat welcome after completion. Edit the name through localized Profile Settings using the same FormInput. Use a generic label when a legacy learner record lacks a name.
- Main tabs switch immediately or with a subtle fade; inner pages use a short push slide with the reverse motion on Back. Lesson steps advance with a gentle transition, sheets rise from the bottom, and buttons move tactually. Prefer 150 to 250 ms for animated transitions. Shorten or remove motion when reduced motion is requested.
- Preserve the surrounding layout during loading. Use existing content-matched skeletons when content takes time, and inline loading on a submitting control. Do not insert redundant full-page loading between ready destinations or require a spinner when no wait occurs. Show a blocking full-page recovery only when the route cannot function, including lost internet; internet recovery hides both the top bar and bottom navigation until connectivity is restored, preserving the suspended route and draft.

Use short, interruptible motion for selection, progress, feedback, playback and locale changes. Tie waveform activity to actual audio. Keep usable input, a clear static reduced-motion state and no jarring blank frames. The mascot may use the approved static expression artwork; show happy after perfect answers, worried for some misses and sad when more than half are missed.

Compare layouts at 320 and 390 dp in both locales. Inspect long labels, clipped glyphs, inner vector bounds, keyboard obstruction, hit targets, tooltip dismissal, Almost/corrected/skipped results, native launch, first-run welcome, name validation/editing and long header names, navigation transitions, loading, recovery and real-device interactions.

## Do's and Don'ts

- Keep one visual source of truth for each component, semantic token and type style. Make changes here before updating actual reusable widgets.
- Keep articles with nouns except when the learner must supply the article. Let long words and tiles wrap.
- Keep four destinations visible on primary screens. Hide navigation inside first-run welcome, exercises, results, Settings and Streak.
- Avoid extra badges, repeated headings and decorative controls. Do not add speech capture, pronunciation scoring, conversations, an arbitrary translator, accounts/sync, streak freeze or personalized mastery thresholds to current scope.
