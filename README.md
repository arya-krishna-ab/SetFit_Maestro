# SetFit Partner App — Maestro E2E Automation Framework

Enterprise-grade Maestro automation framework for the SetFit Partner mobile app.
Covers authentication (7 test cases) with a scalable architecture for future modules.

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
│   └── OtpPage.yaml
│
├── reusable/                    # Multi-screen user journey flows
│   ├── app_launch.yaml          # clearState + launchApp
│   ├── app_reset.yaml           # Soft reset (no clearState)
│   ├── navigate_to_login.yaml   # Welcome → Login
│   ├── enter_phone_number.yaml  # Fill phone + tap Continue
│   └── submit_otp.yaml          # Fill OTP + tap Verify
│
├── utils/                       # Atomic technical helpers
│   ├── wait_helpers.yaml        # extendedWaitUntil strategies
│   ├── scroll_helpers.yaml      # scrollUntilVisible, swipe patterns
│   ├── screenshot_helper.yaml   # Named screenshot capture
│   ├── loader_helper.yaml       # ActivityIndicator wait strategies
│   ├── modal_helper.yaml        # Modal/alert interactions
│   ├── keyboard_helper.yaml     # Software keyboard dismiss
│   └── failure_recovery.yaml   # Modal dismiss, back-to-login, relaunch
│
├── flows/
│   └── auth/                    # Auth module test cases
│       ├── TC001_welcome_screen.yaml
│       ├── TC002_login_valid_phone.yaml
│       ├── TC003_login_invalid_phone.yaml
│       ├── TC004_otp_verification_success.yaml
│       ├── TC005_otp_verification_invalid.yaml
│       ├── TC006_otp_resend.yaml
│       ├── TC007_back_navigation_otp.yaml
│       └── suites/
│           ├── smoke.yaml        # TC001,002,004 — runs on every build
│           ├── sanity.yaml       # TC001 — pre-deployment gate
│           └── regression.yaml  # All 7 TCs — nightly/PRs
│
├── testdata/
│   └── auth/
│       ├── valid_users.yaml     # Descriptors for valid test users
│       └── invalid_users.yaml   # Invalid phone/OTP inputs (safe to commit)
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
│   └── generate_report.sh      # JUnit XML → HTML conversion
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
# Edit .env.qa and fill in real values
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

---

## Test Case Matrix

| ID    | Name                              | Tags                        | Suite(s)             |
|-------|-----------------------------------|-----------------------------|----------------------|
| TC001 | Welcome screen elements           | smoke, sanity, auth         | smoke, sanity, reg   |
| TC002 | Login valid phone → OTP           | smoke, auth, login          | smoke, reg           |
| TC003 | Login invalid phone — negative    | regression, negative        | reg                  |
| TC004 | OTP correct → authenticated       | smoke, auth, otp            | smoke, reg           |
| TC005 | OTP wrong code — error state      | regression, negative        | reg                  |
| TC006 | OTP resend after timer            | regression, otp             | reg                  |
| TC007 | Back from OTP → Login             | regression, navigation      | reg                  |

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

**LoginPage.yaml:** `assert_loaded` | `enter_phone` | `tap_continue` | `assert_button_disabled` | `assert_phone_error` | `assert_continue_enabled` | `full_login`

**OtpPage.yaml:** `assert_loaded` | `enter_otp` | `tap_verify` | `assert_verify_disabled` | `assert_otp_error` | `tap_resend` | `assert_resend_hidden` | `assert_resend_visible` | `wait_for_resend`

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
