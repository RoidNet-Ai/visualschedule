# Store record: Visual Schedule for Kids / جدول طفلي المصور (visualschedule)

Updated 2026-12-20. Copy-ready answers for every store field; API-fillable fields are filled by the workflows in this repo and verified by read-back. Listing copy lives in `fastlane/metadata/`.

## Identity
- Package/bundle: `com.roidnet.visualschedule` · Apple app id: 6848825482
- Version: 1.0.0+7 (Apple version 1.0, build 7)
- Category: Education (Play + Apple primary; no Apple secondary). Adult tool for parents and caregivers (18+); NOT the Apple Kids Category and NOT Play Designed for Families.
- Content: 85 ready routines, 652 picture cards in 14 groups, 133 first-then pairs, English + Arabic (RTL). Latin digits (0-9) in both languages.
- Copyright (Apple): `2026 RoidNet`
- Contact: info@roidnet.com · +905510185488 · https://roidnet.com/
- Privacy: https://roidnet.com/links/app-privacy.html
- Terms of Use (EULA): https://roidnet.com/links/app-terms.html
- Apple release type: MANUAL. Availability: all territories (175/175).

## Ads and purchases
- Contains ads: yes (Google AdMob banner, interstitial, app-open, native labelled "Ad", rewarded; UMP consent flow before SDK start, non-blocking if no form is published yet). The user is an adult (18+ parent or caregiver), so requests are normal adult requests like the other apps: PG ceiling, no age-restricted treatment, non-personalised on every platform. No ATT prompt, no NSUserTrackingUsageDescription, no tracking. Pro removes all ads.
- No parent gate: the account holder and user is an adult. Contact by language (Arabic WhatsApp button, English support email first; no phone number shown as text anywhere).
- In-app purchases: yes, six products, one Pro entitlement:
  pro_weekly $1.99/week, pro_monthly $3.99/month, pro_yearly $19.99/year,
  pro_yearly_discount $12.99/year, pro_lifetime $49.99, pro_lifetime_discount $29.99 (USD base; stores localize).
- Free tier: 35% of every section - 30 of 85 ready routines, 228 of 652 picture cards (35% in each of the 14 groups), 47 of 133 first-then pairs, today board. One rewarded ad opens the full library for 24 hours. Closing the first paywall shows the real discount offer; closing that returns to the app.

## Google Play declarations
- Category: Education. Contains ads: yes. In-app purchases: yes.
- Content rating (IARC): all content questions No; digital purchases Yes; contains ads Yes. Expected Everyone.
- Target audience: 18+ only (parents/caregivers, adult account holder); not Designed for Families, no child-directed treatment.
- Data safety: Advertising ID / device identifiers collected+shared with Google (AdMob) for advertising, advertising (non-personalised on every platform); approximate location collected+shared with Google for advertising (AdMob); purchase history collected+shared with RevenueCat/Google for app functionality (entitlement). No personal info, messages, photos, files, contacts, health, browsing or precise location. Encrypted in transit: yes. Deletion request: info@roidnet.com; on-device data can be cleared in app settings/device storage.
- Ads declaration: contains ads yes. App access: all functionality available without account/login (free tier + rewarded unlock; Pro via store purchase).
- Government/financial/health declarations: none apply. Not a medical device; not a treatment for autism or any condition (stated in the listing).

## Apple declarations
- Primary category: Education. Not in the Kids Category.
- Age rating: 4+ content (all questionnaire items None/No; no unrestricted web access, no UGC); the app is made for adult parents/caregivers (18+), not for children, and is not in the Kids Category.
- App Privacy: Tracking: No for every type. Linked to user: none. Not linked, 9 types: Device ID, Advertising Data, Product Interaction, Coarse Location and Performance Data (Third-Party Advertising + Analytics, Mobile Ads SDK); Crash Data (Analytics + App Functionality); Other Diagnostic Data (Third-Party Advertising + Analytics + App Functionality); User ID and Purchase (App Functionality, RevenueCat). Matches PrivacyInfo.xcprivacy in build 7 (NSPrivacyTracking=false, all 9 types Linked=false and Tracking=false, no tracking domains, no NSUserTrackingUsageDescription). Never declare Tracking Yes.
- Content rights: does not use third-party content (original routine/card text).
- Export compliance: no non-exempt encryption (standard HTTPS only).
- Sign-in: none. Demo account: not required. App Review Notes: `docs/store/review_notes.txt`.

## Pricing study (2026-12-18)
See `docs/competitor-study.md`. Direct competitors charge far more (Lil Planner Plus $5.99/week-$59.99/year with 7 overlapping offers; Visual Schedule Daily Routine from $5.99/week, $119.99 lifetime; Choiceworks and First Then are pay-up-front with no free tier, English-first, no Arabic library). Our ladder (weekly $1.99, monthly $3.99, yearly $19.99, discounted yearly $12.99, lifetime $49.99, discounted lifetime $29.99) is best value with a real free tier, rewarded unlock, and the only full Arabic card library + RTL layout.
