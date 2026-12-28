# umDeutsch architecture

umDeutsch targets Android with Flutter and Dart. This document defines the planned structure and behavior, not completed implementations or an obligation to use a particular library. The course begins with a CEFR-aligned A1 starter unit of five practical lessons, not a complete or certified A1 curriculum. Learners enter a local display name once without signing in; progress is local, while the app requires internet access.

## Code organization

```text
lib/
  main.dart                 Bootstrap and restore learner state
  app/                      App shell, routes, locale and connection gate
  core/
    theme/                  Semantic tokens and shared component styles
    widgets/                Reusable navigation, controls and feedback
    services/               Connectivity, text-to-speech and storage adapters
  learning/
    domain/                 Questions, evaluation, scoring and correction rules
    presentation/           Session controller, player and exercise widgets
  data/                     Course content and learner progress repositories
  features/
    welcome/                First-run introduction and display name
    home/                   Roadmap and lesson entry
    practice/               Review selection and session creation
    words/                  Learned vocabulary, search and lookup
    profile/                Progress summary and language settings
    streak/                 Calendar and daily activity summary
  l10n/                     English and German interface strings
test/                       Domain and widget tests
integration_test/           Journeys and app restarts
assets/
  branding/                 Approved Figma mascot, wordmark and platform artwork
  illustrations/
    flags/                  Bundled German and UK flag SVGs
    openmoji/               Bundled color SVGs and license
  fonts/                    Locally bundled licensed font files
```

Keep the learning engine independent of Flutter widgets, audio and persistence so its rules can be tested in plain Dart. Presentation renders state and sends actions to a controller. Repositories isolate content and persistence; services wrap device capabilities. Reuse one player for lessons and Practice, one Streak model and one token/widget library. Keep the state-management, persistence, animation and routing package choices open until implementation warrants them.

## State ownership

| Owner | Owns | Lifetime |
| --- | --- | --- |
| Widget | Focus, animation, tooltip visibility and transient selection | Until dismissal or disposal |
| Session controller | Mode, current prompt, draft, ordered tokens, assistance policy, first attempts, eligible skips, correction queue and session ID | One lesson or practice round |
| Learner repository | Completed lesson IDs, saved lesson position, learned vocabulary IDs, review history, XP ledger and qualifying dates | Across launches |
| Preferences repository | Display name, welcome completion, locale, one-time immersion flag and next switch-back confirmation variant | Across launches |
| Audio service | Current utterance, readiness, playback status and cancellation | One active playback at a time |

Use local widget state for ephemeral presentation. Expose observable learner and session state to dependent screens without coupling their domain rules to a specific state library. Persistence is a separate responsibility. The setup includes `shared_preferences` for lightweight local preferences; learner-progress storage remains a separate implementation decision.

## Launch and navigation

Configure the Android native launch theme with the shared mask-safe mark and sunshine background defined in DESIGN.md. Restore welcome completion, display name, learner state, locale and connection state before the first Flutter frame when quick. During actual startup initialization, render the branded first frame or the target screen's content-matched loading or blocking recovery state as appropriate. Do not introduce a separate Flutter splash route, artificial delay or blank loading frame.

On a genuinely new install, the single welcome screen collects a trimmed nonblank display name. Save the name and welcome completion together before entering Home at A1; subsequent launches bypass welcome. Existing learner records without a name use a generic label until edited. The shared header observes display name from preferences, and Profile Settings uses the same NameForm to edit and validate it locally. There is no skip, account, placement test or additional onboarding question.

Maintain four top-level destinations and their scroll position. The following route names describe the intended routing contract, not a package choice.

| Route | Behavior |
| --- | --- |
| /welcome | First-run welcome only; Get started requires a nonblank trimmed name and opens Home. |
| /home | Default entry after welcome; start/resume the next unlocked lesson, replay completed lessons; after the starter unit, open Practice. |
| /lesson/:id | Shared player in lesson mode: teaching, guided work, assessment, mandatory corrections if needed, then result. Leaving early confirms exit and retains lesson position; Back restores Home. |
| /lesson/:id/result | Full-page lesson result with Continue; third distinct completion shows the immersion notice, then Startseite. |
| /practice | Start mixed, missed-question review, vocabulary, German/English reading comprehension, or written translation. First use directs to Home; missed review is disabled when caught up. |
| /practice/:mode | Same player in practice mode, with curated learned content; confirm leave and discard unfinished practice round. |
| /practice/result | Full-page practice result; Continue returns to Practice. |
| /words | Learned vocabulary, newest first; search, incremental load, first-tap gloss and second-tap translation sheet. First use opens Home. |
| /profile | Progress and Settings; profile opens from the parrot avatar in the bottom navigation. |
| /profile/settings | Edit display name, language selector (Deutsch and English), help/tooltips, reversible switch-back confirmation; Back returns to Profile. |
| /streak | Shared calendar from the header flame or a qualifying completion prompt; Back returns to the caller. |

Welcome, player, results, Settings and Streak have no bottom navigation and are not additional primary destinations. Translation sheets and exit/confirmation prompts belong to their owning views. No independent Review step after result. Keep navigation responsive: shared transition rules follow DESIGN.md, honor reduced motion and never impose loading or splash screens between ready views.

## Learning session

1. Load curated questions and acceptable answer variants appropriate to the learner's current unit. Lesson mode introduces a dialogue, vocabulary with German articles, one concise grammar rule and guided work before assessment. Practice reviews learned concepts, written translation and comprehension in both directions. Use the four assessment types: multiple choice, typed writing, listening comprehension and sentence construction. Illustrated article and article+noun selection use the multiple-choice engine, not a new assessment category.
2. Keep interface locale independent of exercise language and answer language. Use per-question eligibility for word lookup; allow help for guided/assisted prompts but suppress answer-revealing hints in independent assessments. German nouns carry their articles; exceptions are intentional blank article exercises. Store canonical words unhyphenated and accepted grammatical alternatives explicitly.
3. Evaluate an eligible first submission once. Correct advances; ordinary incorrect records a first-try miss, presents feedback and queues that question once. Almost (meaning is close but not fully correct) gives one small cue and a guided retry without answer disclosure. The original attempt remains incorrect for first-try scoring; queue it only if the guided retry is still unresolved.
4. Finish first-pass questions before repeating queued misses. Keep corrections in their own phase. Remove a queued question only after a correct retry or when listening becomes ineligible and the item must be skipped. Tile identity, not text, distinguishes duplicate words; allow tap/drag, undo and reordering before Check answer.
5. When the queue is empty, commit the result once. Accuracy is correct first attempts divided by eligible scored questions, excluding skipped listening; report skips and omit percentage if there are no scored items. Never inflate accuracy after repairs. Lesson results show first-try score and XP. Practice shows reviewed/scored counts and first-try score, not a separate XP award scheme.

Example: one correct answer, one Almost resolved on its guided retry, one wrong answer and one skipped audio question yield **1/3** first-try accuracy. The wrong item must be corrected before completion; its correction does not alter 1/3, and the skipped item never enters the queue.

## Persistence, progress and recovery

Persist completion and scoring against stable session and lesson IDs so duplicate callbacks, retries or replays cannot award duplicate progress or XP. Count a qualifying lesson once. For a first completed distinct lesson with scored items, award `max(5, round(20 × firstAttemptAccuracy))`, with accuracy as a fraction calculated before rounding the displayed percentage. For example 100% earns 20 XP, 75% earns 15, 2/3 earns 13, and 25% earns 5. Replays and correction attempts do not add extra awards. Do not invent a score or XP computation for an all-skipped result. Home, Words, Practice and Profile observe the same learner state. Words queries learned IDs only, searches canonical German and English before pagination, and appends the next page without resetting scroll.

A qualifying scored exercise, completed lesson or meaningful vocabulary review can advance today's shared streak once per local calendar date; passive browsing and audio replay do not qualify. Show completed, missed, today and upcoming days, and break the streak on a missed day. Streak freeze is not part of the current implementation.

Atomically persist the completed lesson ID set, German locale and one-time switch flag when the third distinct lesson finishes. Show one introductory notice after results, then Startseite. Replays and Practice do not trigger it. Retain user choice across launches; German selection is direct, and intentional English selection opens one bilingual confirmation variant, alternating variants per opening. Keeping German dismisses; switching applies English and returns to Settings. Hold an eligible interface label to see its other-language meaning without preventing normal navigation. First tap on an eligible learning word reveals its short meaning and second tap opens its translation/pronunciation sheet.

Check audio eligibility before showing listening, and start playback once on entry. Waveform or shared speaker toggles an existing utterance, with activity reflecting actual playback. A missing/failed audio item is skipped automatically and excluded from scoring and correction; “Can’t listen now” also skips without penalty. If playback fails during correction, remove the existing queue entry and exclude that now-ineligible item from the final first-try denominator. Cancel on navigation, ignore stale callbacks and provide an accessible stop/replay target. Do not open a separate audio-unavailable assessment.

On internet loss, block the current route and retain its session/draft; Retry checks actual connectivity and restores the same context only after reconnection. Distinguish local data error, loading, empty/caught-up and no search match. Presentation uses content-matched skeletons for pending content and inline loading for submissions; do not block ready navigation. Preserve query on Words Retry; reload lesson/Home data using the corresponding recovery state. No offline learning mode or assumed backend.

Keep the Android platform scaffold tracked because the native launch theme, app label, internet permission and TTS engine visibility declaration are required for a working release build. Regenerate launcher and splash resources with `dart run flutter_launcher_icons` and `dart run flutter_native_splash:create` from the checked-in `pubspec.yaml` configuration; native manifest and Gradle changes remain in the tracked Android scaffold. No microphone access is necessary for pronunciation playback alone. Bundle the selected visual assets locally, retaining their original sources and required attribution/license notices as specified in DESIGN.md.

## Verification

- Domain tests: nonblank trimmed display name, once-only welcome completion, accepted answers, repeated word token identities, first-attempt scoring, one Almost retry, multiple misses, skipped/zero-score denominator, audio becoming ineligible during correction, once-only completion and XP, lesson replay/immersion flag, date rollover and missed streak day.
- Widget tests: shared welcome copy and NameForm in welcome and Settings, disabled empty name, long name header ellipsis, reusable exercise controls, article selection and picture-to-word, eligible/disabled hints, two-tap lookup, feedback, correction count and progress, latest/search/empty/loading/retry words, EN/DE Settings and label help, 320/390 dp, enlarged text, keyboard, focus, pointer and compact chip touch targets.
- Android integration tests on a clean build: native launch, fresh welcome and completion persistence, local name edit, restored locale/state, slow startup and interrupted transitions without blank frames, real device playback/skip, unavailable audio, offline recovery mid-answer, restart persistence, third **distinct** lesson auto-switch, reversal through Profile settings, each confirmation variant, Streak entry/back, reduced motion and accessibility. Verify bundled artwork and its license notices, the native release manifest and actual APK behavior before claiming these are implemented.

Deferred: speech recognition and pronunciation scoring, read-aloud/spoken translation assessment, scripted or AI conversations, full-text translation service, accounts/sync/social, streak freeze and personalized mastery-based hint fading. Current scope uses deterministic per-question assistance.

Use [DESIGN.md](DESIGN.md) for visual tokens and interaction details. Update this document when a real architectural decision changes.
