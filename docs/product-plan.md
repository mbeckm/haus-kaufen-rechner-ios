# Product Plan

## M0 Project Scaffold And Domain Model

- Create native SwiftUI iOS project in its own repo/workspace.
- Target iOS 17+.
- Port pure calculator behavior from `app.js`:
  - purchase taxes, broker, notary, closing costs
  - annuity loan payment
  - monthly cost model including vacancy
  - 40-year property/ETF projection
  - special repayment from positive cashflow capped at 5% per year
  - exit costs at sale
- Add representative calculator tests.
- Keep Figma linked and record design decisions as they become concrete.

Status on 2026-06-16: local scaffold, calculator model, guided input foundation, tests, and an `M0 / Native foundation synced` frame in Figma are in place. Build/test execution is blocked until the Xcode license is accepted on this Mac.

## M1 Guided Input Flow

- Build SwiftUI guided number-entry flow for:
  - purchase price
  - modernization
  - rent as total or rent-per-m2
  - equity
  - loan years
- Add keypad haptics, validation, progress, back/next states, and previews.
- Verify in Simulator with screenshots.

## M2 Result Screen With Charts

- Build verdict card and result breakdown.
- Add Swift Charts for cashflow and long-term property versus ETF comparison.
- Add quick tuning controls for rent, interest, loan years, and value-growth scenarios.
- Verify chart layout across compact and larger iPhone sizes.

## M3 Saved Deals Via SwiftData

- Model saved deals with schema versioning and a stable signature.
- Support save, update, duplicate-as-copy, delete, undo delete, and open deal.
- Keep the saved-deal cap at 30 unless product behavior changes.
- Add persistence tests where practical.

## M4 Rent Estimate With MapKit/Location And Condition Interaction

- Use MapKit/CoreLocation for address and pin-driven location selection.
- Port the city baseline rent table and condition multipliers.
- Rebuild the condition interaction natively with restrained motion and accessibility alternatives.
- Keep the estimate honest when city precision is unknown.

## M5 Polish, Haptics, Accessibility, App Store Readiness

- Audit Dynamic Type, VoiceOver labels, reduced motion, color contrast, and input ergonomics.
- Add the intentional haptic vocabulary across finished flows.
- Prepare app icon, launch behavior, privacy strings, and App Store metadata.
- Run build, tests, previews, simulator walkthrough, and performance checks before release.
