# AGENTS.md

## Native Rebuild Rules

- Build a native SwiftUI app, not a WebView wrapper.
- Target iOS 17+ unless a milestone explicitly chooses broader support.
- Keep calculation logic pure, deterministic, and covered by tests before growing UI around it.
- Use SwiftUI, Swift Charts, SwiftData, MapKit/CoreLocation, and XCTest/Swift Testing where they fit the milestone.
- Keep files small and feature-scoped. Prefer value types for calculation inputs and results.
- Treat haptics as a restrained vocabulary:
  - keypad tap: light impact
  - valid step advance: light impact
  - saved deal success: success notification
  - scenario selection tick: light impact
  - invalid action warning: warning notification

## Source And Design References

- Source web app: `https://github.com/mbeckm/haus-kaufen-rechner`
- Figma design file: `https://www.figma.com/design/WyByyxzocjnbkbNh5W3lGR`
- Seeded Figma page: `00 Product Direction`

## Plugin Workflow

- Use the Build iOS Apps plugin for SwiftUI patterns, simulator verification, build/run/debug, screenshots, and UI inspection.
- Use the Figma plugin when design decisions are made or screens/components need to be reflected in the seeded Figma file.
- Use the GitHub connector to read the private web repo and, once the iOS repo exists, to create issues/PRs or inspect remote state.
- Use subagents only for clearly parallel work such as web app inventory, design inventory, domain-model porting, and focused UI implementation.

## Verification Expectations

- Every domain change should run calculator tests.
- Every meaningful UI milestone should include SwiftUI previews and simulator verification.
- If `xcodebuild`, local Git, Swift, or Python commands fail with the Xcode license message, stop verification and ask Marvin to run:

```sh
sudo xcodebuild -license
```

## Current Remote Status

As of 2026-06-16, `mbeckm/haus-kaufen-rechner-ios` was not found through the GitHub connector. Create an empty private repo with that name before pushing this project.

