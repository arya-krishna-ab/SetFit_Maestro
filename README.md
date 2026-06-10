# SetFit Partner App — Maestro E2E Automation Framework

Enterprise-grade Maestro automation framework for the SetFit Partner mobile app.
Covers authentication (**35 test cases** across happy paths, validation,
negative scenarios, multi-gym flows, sessions, and persona E2Es) with a
scalable architecture for future modules.

---

## Framework Architecture

```
maestro/
├── config/                      # Environment and platform configuration
│   ├── base.yaml                # Shared timeouts, defaults, metadata
│   ├── env/                     # Per-environment overrides
│   │   ├── qa.yaml
│   │   ├── uat.yaml
│   │   └── prod.yaml
│   └── platforms/               # Android/iOS platform overrides
│       ├── android.yaml
│       └── ios.yaml
│
├── constants/
│   └── selectors.yaml           # Single source of truth for all element IDs
│
├── pages/                       # Page Object Model — one file per screen
│   ├── WelcomePage.yaml
│   ├── LoginPage.yaml
│   ├── OtpPage.yaml
│   ├── EnterGymDetailsPage.yaml
│   ├── LocationSelectionPage.yaml
│   └── GymSelectionPage.yaml
│
├── reusable/                    # Multi-screen user journey flows
│   ├── app_launch.yaml          # clearState + launchApp
│   ├── app_reset.yaml           # Soft reset (no clearState)
│   ├── navigate_to_login.yaml   # Welcome → Login
│   ├── enter_phone_number.yaml  # Fill phone + tap Continue
│   ├── submit_otp.yaml          # Fill OTP + tap Verify
│   ├── complete_login.yaml      # Welcome → Login → OTP submitted
│   ├── enter_gym_details.yaml   # Fill new-user gym details and Continue
│   └── select_gym.yaml          # Pick a gym on the post-OTP selection list
│
├── utils/                       # Atomic technical helpers
│   ├── wait_helpers.yaml        # extendedWaitUntil strategies
│   ├── scroll_helpers.yaml      # scrollUntilVisible, swipe patterns
│   ├── screenshot_helper.yaml   # Named screenshot capture
│   ├── loader_helper.yaml       # ActivityIndicator wait strategies
│   ├── modal_helper.yaml        # Modal/alert interactions
│   ├── keyboard_helper.yaml     # Software keyboard dismiss
│   └── failure_recovery.yaml    # Modal dismiss, back-to-login, relaunch
│
├── flows/
│   └── auth/                    # Auth module test cases (TC001 – TC035)
│       ├── TC001_welcome_screen.yaml
│       ├── TC002_login_valid_phone.yaml
│       ├── TC003_login_invalid_phone.yaml
│       ├── TC004_otp_verification_success.yaml
│       ├── TC005_otp_verification_invalid.yaml
│       ├── TC006_otp_resend.yaml
│       ├── TC007_back_navigation_otp.yaml
│       ├── TC008_login_phone_auto_formatting.yaml
│       ├── TC009_login_phone_max_length.yaml
│       ├── TC010_login_phone_blur_error.yaml
│       ├── TC011_login_error_clears_on_retype.yaml
│       ├── TC012_login_country_code_and_badge.yaml
│       ├── TC013_login_loading_state.yaml
│       ├── TC014_otp_phone_displayed.yaml
│       ├── TC015_otp_verify_disabled_partial.yaml
│       ├── TC016_otp_backspace_focus.yaml
│       ├── TC017_otp_non_digit_rejected.yaml
│       ├── TC018_otp_manual_verify_tap.yaml
│       ├── TC019_otp_resend_resets_digits.yaml
│       ├── TC020_gym_details_screen_loaded.yaml
│       ├── TC021_gym_details_required_validation.yaml
│       ├── TC022_gym_details_contact_name_alpha_only.yaml
│       ├── TC023_gym_details_email_validation.yaml
│       ├── TC024_gym_details_valid_submission.yaml
│       ├── TC025_location_home_screen.yaml
│       ├── TC026_location_search_mode_toggle.yaml
│       ├── TC027_location_search_query_clear.yaml
│       ├── TC028_location_permission_denied_modal.yaml
│       ├── TC029_gym_selection_multi_gym.yaml
│       ├── TC030_gym_selection_happy_path.yaml
│       ├── TC031_e2e_new_user_full_flow.yaml
│       ├── TC032_e2e_existing_user_single_gym.yaml
│       ├── TC033_session_relaunch_unauthenticated.yaml
│       ├── TC034_session_relaunch_authenticated.yaml
│       ├── TC035_welcome_focus_returns_to_login.yaml
│       └── suites/
│           ├── smoke.yaml              # TC001, TC002, TC004 — every build
│           ├── sanity.yaml             # TC001 — pre-deployment gate
│           ├── regression.yaml         # Original 7 TCs — nightly/PRs
│           ├── login_validation.yaml   # TC008–TC013, TC035
│           ├── otp_extended.yaml       # TC014–TC019
│           ├── new_user_onboarding.yaml # TC020–TC027
│           ├── multi_gym.yaml          # TC029–TC030
│           ├── location.yaml           # TC025–TC027
│           ├── session.yaml            # TC033–TC034
│           ├── e2e.yaml                # TC031–TC032
│           └── full_regression.yaml    # All 35 TCs (existing + new)
│
├── testdata/
│   └── auth/
│       ├── valid_users.yaml          # Descriptors for valid test users
│       ├── invalid_users.yaml        # Invalid phone/OTP inputs (safe to commit)
│       ├── new_user.yaml             # New-user / multi-gym / single-gym personas
│       └── gym_details_invalid.yaml  # Boundary inputs for the gym-details form
│
├── hooks/
│   ├── before_each.yaml         # clearState + launchApp
│   ├── after_each.yaml          # Screenshot + stopApp
│   ├── before_all.yaml          # Suite-level app reachability check
│   └── after_all.yaml           # Suite-level teardown
│
├── scripts/
│   ├── run_tests.sh             # Local/CI test runner
│   ├── run_parallel.sh          # Run Android + iOS simultaneously
│   └── generate_report.sh       # JUnit XML → HTML conversion
│
├── .ci/
│   ├── github-actions/
│   │   ├── maestro-android.yml  # Android workflow
│   │   ├── maestro-ios.yml      # iOS workflow
│   │   └── maestro-parallel.yml # Parallel nightly workflow
│   └── jenkins/
│       └── Jenkinsfile          # Jenkins parallel pipeline
│
├── reports/                     # JUnit XML + HTML reports (gitignored)
├── screenshots/                 # Captured screenshots (gitignored)
├── logs/                        # Test logs (gitignored)
├── .env.example                 # Template for environment files
└── .gitignore
```

---

## Quick Start

### Prerequisites

```bash
# Install Maestro CLI
curl -fsSL "https://get.maestro.mobile.dev" | bash

# Verify
maestro --version
```

### 1. Set up environment variables

```bash
cp .env.example .env.qa
# Edit .env.qa and fill in real values (see "Environment variables" below)
```

### 2. Run smoke suite on Android

```bash
cd D:\SetFit\maestro
./scripts/run_tests.sh smoke qa android
```

### 3. Run a single test case

```bash
maestro test \
  --env APP_ID=com.setfit.partnerapp.qa \
  --env VALID_PHONE=9876543210 \
  --env VALID_OTP=123456 \
  flows/auth/TC002_login_valid_phone.yaml
```

### 4. Run with JUnit report

```bash
maestro test \
  --format junit \
  --output reports/results.xml \
  --env APP_ID=com.setfit.partnerapp.qa \
  --env VALID_PHONE=9876543210 \
  --env VALID_OTP=123456 \
  flows/auth/suites/regression.yaml
```

### 5. Full regression (all 35 TCs across every persona)

```bash
maestro test \
  --env APP_ID=com.setfit.partnerapp.qa \
  --env VALID_PHONE=$VALID_PHONE \
  --env VALID_PHONE_NEW_USER=$VALID_PHONE_NEW_USER \
  --env VALID_PHONE_MULTI_GYM=$VALID_PHONE_MULTI_GYM \
  --env VALID_PHONE_SINGLE=$VALID_PHONE_SINGLE \
  --env VALID_OTP=$VALID_OTP \
  --env TEST_GYM_ID=$TEST_GYM_ID \
  --env TEST_GYM_NAME="$TEST_GYM_NAME" \
  --env TEST_CONTACT_NAME="$TEST_CONTACT_NAME" \
  --env TEST_EMAIL=$TEST_EMAIL \
  flows/auth/suites/full_regression.yaml
```

---

## Test Case Matrix

### Core (TC001 – TC007)

| ID    | Name                              | Tags                        | Suite(s)             |
|-------|-----------------------------------|-----------------------------|----------------------|
| TC001 | Welcome screen elements           | smoke, sanity, auth         | smoke, sanity, reg   |
| TC002 | Login valid phone → OTP           | smoke, auth, login          | smoke, reg           |
| TC003 | Login invalid phone — negative    | regression, negative        | reg                  |
| TC004 | OTP correct → authenticated       | smoke, auth, otp            | smoke, reg           |
| TC005 | OTP wrong code — error state      | regression, negative        | reg                  |
| TC006 | OTP resend after timer            | regression, otp             | reg                  |
| TC007 | Back from OTP → Login             | regression, navigation      | reg                  |

### Extended coverage (TC008 – TC035)

| ID    | Area        | Description                                                                  |
|-------|-------------|------------------------------------------------------------------------------|
| TC008 | Login       | Phone auto-grouped to `987 654 3210` (3-3-4 format)                          |
| TC009 | Login       | 10-digit cap — extra digits ignored                                          |
| TC010 | Login       | Blur with partial phone shows 10-digit error                                 |
| TC011 | Login       | Phone error clears on next keystroke                                         |
| TC012 | Login       | `+91` displayed and not editable, Gym Partner badge visible                  |
| TC013 | Login       | Continue button shows loading spinner during sendOtp                         |
| TC014 | OTP         | Subtitle echoes the user's phone number                                      |
| TC015 | OTP         | Verify stays disabled until all 6 boxes filled                               |
| TC016 | OTP         | Backspace clears digit and moves focus back                                  |
| TC017 | OTP         | Non-digit input is silently rejected                                         |
| TC018 | OTP         | Sequential digit entry → verify navigates                                    |
| TC019 | OTP         | Resend clears digits and restarts timer                                      |
| TC020 | Gym Details | Screen loads with all 3 fields, button disabled                              |
| TC021 | Gym Details | `Gym name is required` validation on blur                                    |
| TC022 | Gym Details | Contact name strips digits/specials, enforces min 3                          |
| TC023 | Gym Details | Email format validation rejects malformed addresses                          |
| TC024 | Gym Details | Valid submission → LocationSelection                                         |
| TC025 | Location    | Home screen elements + title visible                                         |
| TC026 | Location    | Search facade ↔ Cancel toggle                                                |
| TC027 | Location    | Search input shows clear icon; tap clears query                              |
| TC028 | Location    | Permission-denied modal + Enter Manually fallback                            |
| TC029 | Multi-gym   | GymSelection screen renders after OTP                                        |
| TC030 | Multi-gym   | Selecting a gym dismisses GymSelection                                       |
| TC031 | E2E         | New user — Welcome → Login → OTP → Gym Details → Location                    |
| TC032 | E2E         | Existing single-gym partner reaches Main                                     |
| TC033 | Session     | Unauthenticated relaunch returns to Welcome                                  |
| TC034 | Session     | Authenticated relaunch restores session                                      |
| TC035 | Navigation  | `useFocusEffect` clears stale Login error on re-entry                        |

Every TC's YAML header carries a source-code citation (file + handler in
`setfit-partner-app/src`) so when the implementation changes you can follow
the breadcrumbs to keep the test honest.

### Suite catalog

| Suite                     | Scope                                            |
|---------------------------|--------------------------------------------------|
| `smoke.yaml`              | TC001, TC002, TC004 — runs on every build        |
| `sanity.yaml`             | TC001 — pre-deployment gate                      |
| `regression.yaml`         | Original 7 TCs — nightly/PRs                     |
| `login_validation.yaml`   | TC008–TC013, TC035                               |
| `otp_extended.yaml`       | TC014–TC019                                      |
| `new_user_onboarding.yaml`| TC020–TC027                                      |
| `multi_gym.yaml`          | TC029–TC030                                      |
| `location.yaml`           | TC025–TC027                                      |
| `session.yaml`            | TC033–TC034                                      |
| `e2e.yaml`                | TC031–TC032                                      |
| `full_regression.yaml`    | All 35 TCs (existing + new)                      |

---

## Environment variables

The legacy suites only needed `VALID_PHONE` and `VALID_OTP`. The new persona
tests require additional env vars (also documented in
`testdata/auth/new_user.yaml`):

```
VALID_PHONE                — generic phone for legacy TC002/TC004/etc.
VALID_OTP                  — OTP bypass code in QA
VALID_PHONE_NEW_USER       — phone that triggers EnterGymDetailsScreen
VALID_PHONE_MULTI_GYM      — phone that returns multi-gym selection
VALID_PHONE_SINGLE         — fully-onboarded single-gym partner
TEST_GYM_ID                — gymId visible in multi-gym list (for TC030)
TEST_GYM_NAME              — fillable gym name (e.g. "Zenith Fitness")
TEST_CONTACT_NAME          — alphabetic name (e.g. "Arya Krishna")
TEST_EMAIL                 — valid email (e.g. "qa+partner@setfit.com")
```

---

## Page Object Model Pattern

Each page file accepts an `ACTION` env var to select the operation. This keeps test cases readable and eliminates selector duplication.

```yaml
# In your test case:
- runFlow:
    file: ../../pages/LoginPage.yaml
    env:
      ACTION: "full_login"
      PHONE_NUMBER: "${VALID_PHONE}"
```

Supported actions per page:

**WelcomePage.yaml:** `assert_loaded` | `tap_get_started` | `assert_carousel` | `full_welcome`

**LoginPage.yaml:** `assert_loaded` | `enter_phone` | `tap_continue` | `assert_button_disabled` | `assert_phone_error` | `assert_continue_enabled` | `full_login`

**OtpPage.yaml:** `assert_loaded` | `enter_otp` | `tap_verify` | `assert_verify_disabled` | `assert_otp_error` | `tap_resend` | `assert_resend_hidden` | `assert_resend_visible` | `wait_for_resend`

**EnterGymDetailsPage.yaml:** `assert_loaded` | `assert_button_disabled` | `enter_gym_name` | `enter_contact_name` | `enter_email` | `blur_gym_name` | `tap_continue` | `assert_continue_enabled` | `assert_gym_name_error` | `assert_contact_name_error` | `assert_email_error` | `full_submit`

**LocationSelectionPage.yaml:** `assert_loaded` | `assert_title` | `tap_search_facade` | `assert_search_mode` | `enter_search_query` | `assert_clear_visible` | `tap_clear_search` | `tap_search_cancel` | `tap_current_location` | `assert_permission_modal` | `tap_enter_manually` | `tap_open_settings` | `assert_error_modal`

**GymSelectionPage.yaml:** `assert_loaded` | `assert_gym_visible` | `tap_gym` | `tap_first_gym` | `assert_error_modal` | `dismiss_error_modal`

---

## Selector Strategy

All selectors use `testID` from the React Native source, which maps to:
- **Android:** `resource-id` (resolved automatically by Maestro)
- **iOS:** `accessibilityIdentifier` (resolved automatically by Maestro)

Reference: `constants/selectors.yaml` for the full registry. Never hardcode selector strings in test flows.

### Selector priority (most → least stable)

1. `id: "testID-value"` — testID from source code ← **use this always**
2. `text: "Exact Label"` — visible text ← use for screens without testID
3. `index:` — positional ← never use; breaks with UI changes

---

## Adding a New Module

1. Create `pages/<ScreenName>Page.yaml` with `ACTION`-based operations
2. Create `reusable/<module>_flow.yaml` for common journeys
3. Create `flows/<module>/TC0XX_*.yaml` for each test case
4. Create `flows/<module>/suites/{smoke,sanity,regression}.yaml`
5. Add new selectors to `constants/selectors.yaml`
6. Add test data to `testdata/<module>/`

---

## CI/CD Integration

### GitHub Actions

Copy workflow files from `.ci/github-actions/` to `.github/workflows/`:

```bash
cp .ci/github-actions/maestro-android.yml ../.github/workflows/
cp .ci/github-actions/maestro-ios.yml      ../.github/workflows/
cp .ci/github-actions/maestro-parallel.yml ../.github/workflows/
```

### Required GitHub Secrets

```
ANDROID_APP_ID          — e.g. com.setfit.partnerapp.qa
IOS_APP_ID              — e.g. com.setfit.partnerapp.qa
QA_API_BASE_URL         — QA API base URL
QA_MAP_API_KEY          — Google Maps API key
GOOGLE_WEB_CLIENT_ID    — Google OAuth client ID
APPLE_CONFIG_BUNDLE_ID  — Apple bundle ID
QA_VALID_PHONE          — Test phone number (registered in QA)
QA_VALID_OTP            — OTP bypass code for QA environment
QA_VALID_PHONE_NEW_USER — Phone whose verifyOtp returns isNewUser=true
QA_VALID_PHONE_MULTI_GYM — Phone whose verifyOtp returns a multi-gym list
QA_VALID_PHONE_SINGLE   — Existing single-gym partner phone
QA_TEST_GYM_ID          — gymId expected in multi-gym list (TC030)
QA_TEST_GYM_NAME        — Display name used in EnterGymDetailsScreen
QA_TEST_CONTACT_NAME    — Alphabetic contact name (3–50 chars)
QA_TEST_EMAIL           — Valid email for the gym details form
SLACK_WEBHOOK_URL       — (optional) Slack notifications
```

---

## Best Practices

### Naming conventions
- Test files: `TC{NNN}_{snake_case_description}.yaml` — sortable, traceable
- Page files: `{ScreenName}Page.yaml` — maps 1:1 to React Native screens
- Reusable flows: `{verb}_{noun}.yaml` — e.g. `complete_login.yaml`
- Screenshots: `{TCNNN}_{step_description}` — chronologically sortable

### Flakiness prevention
- Always use `extendedWaitUntil` before asserting — never assert on elements without a preceding wait
- Use `waitForAnimationToEnd` after any navigation or tap that triggers a transition
- Use `wait_loader_gone` util after any API-triggering action
- Never use `sleep` — always wait for a specific condition

### Stability rules
- `before_each.yaml` (clearState + launchApp) before every test — guarantees isolation
- `after_each.yaml` (screenshot + stopApp) after every test — captures final state
- All secrets via env vars — never in YAML files

### Mobile synchronization
- OTP timer wait: use `extendedWaitUntil` with `timeout: 75000` — not a fixed sleep
- Network responses: `wait_loader_gone` with `timeout: 15000`
- Screen transitions: `waitForAnimationToEnd` with `timeout: 3000`
- Keyboard: always `hideKeyboard` before asserting button states

### Accessibility ID strategy (React Native → Maestro)
React Native `testID` prop is the canonical accessibility identifier:

| React Native prop | Android mapping           | iOS mapping                | Maestro selector    |
|-------------------|---------------------------|----------------------------|---------------------|
| `testID="foo"`    | `resource-id: "*/id/foo"` | `accessibilityIdentifier`  | `id: "foo"`         |

Maestro normalizes this automatically — use `id: "foo"` in all flows regardless of platform.

For elements without `testID` (e.g., partner badge, screen titles), use `text:` with the exact string from `constants/selectors.yaml`.

### Enterprise maintainability
- **Zero selector duplication:** All IDs live only in `constants/selectors.yaml` and page files
- **Single responsibility:** Each page file owns exactly one screen; each reusable flow owns exactly one user journey
- **Parameterization over duplication:** Flows accept env vars for variation — never copy a flow to change one value
- **Test data separation:** `testdata/` files document what inputs exist; actual values come from environment variables at runtime
- **Fail fast:** `before_each` clearState means a broken previous test cannot contaminate the next
