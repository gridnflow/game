# Bug & Error Log

## Format
Each entry: date | description | cause | fix

---

## Resolved

### 2026-05-31 — `withOpacity` deprecation warnings
**Description:** IDE flagged all `withOpacity()` calls as deprecated.
**Cause:** Flutter 3.x deprecated `Color.withOpacity()` in favour of `Color.withValues(alpha:)` to avoid floating-point precision loss.
**Fix:** Replaced all occurrences with `.withValues(alpha: x)`.

### 2026-05-31 — Headless Chrome screenshot blank on first attempt
**Description:** `chrome --headless --screenshot` produced a white image.
**Cause:** Flutter web requires JS execution to render; screenshot was taken before the Dart VM initialised.
**Fix:** Added `--virtual-time-budget=5000` and `--run-all-compositor-stages-before-draw` flags.

### 2026-05-31 — macOS build failed (`xcodebuild` not found)
**Description:** `flutter build macos` exited with code 72.
**Cause:** Xcode is not fully installed (Command Line Tools only).
**Fix:** Switched target to Chrome web (`-d chrome`) and Android emulator (`-d emulator-5554`).

### 2026-05-31 — `SnakeGamePage` missing `repository` parameter
**Description:** Compile error — named parameter `repository` not defined.
**Cause:** `main.dart` was updated to inject `GameRepositoryImpl` but `SnakeGamePage` constructor still had no parameter.
**Fix:** Added `required this.repository` to `SnakeGamePage` and wired it up in `_SnakeGamePageState.initState()`.

---

## Open

*(none)*
