# MineCrawler v1.2.0 — Store Listing

## What's New (Release Notes)

**Gear Up Before You Crawl** — Spend your hard-earned coins on power-up boosts before each run. Start with a Scanner, Shield, Medkit, or Double Score to push deeper than ever.

**Smarter Motivation** — After each run, see exactly how close you were to the next zone, a new personal best, or unlocking an achievement. One more run might be all it takes.

**Streak Protection** — Your daily streak matters. Get timely reminders when your streak is at risk, so you never lose progress by accident.

**Better Ad Experience** — Ads now earn you 25 coins each, blend naturally into the app, and feel less intrusive overall.

## Version

- **Version Name:** 1.2.0
- **Build Number:** 9

## Pre-Release Checklist

- [ ] Replace placeholder production ad IDs in `app_constants.dart`:
  - Native Ad (Android + iOS)
  - App Open Ad (Android + iOS)
  - Rewarded Interstitial (Android + iOS)
- [ ] Create new ad units in AdMob console
- [ ] Test all ad placements on real devices
- [ ] Verify premium users see no ads
- [ ] Test pre-run boost sheet coin deduction
- [ ] Verify coin multiplier doubles earnings correctly
- [ ] Check streak warning shows correctly for streak >= 3
- [ ] Run full QA pass on all game modes
- [ ] Build release APK/IPA
- [ ] Submit to App Store Connect and Google Play Console
