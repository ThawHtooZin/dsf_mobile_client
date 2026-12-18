# Mobile release QA checklist

Tested on 17 December 2026 using the Android release APK on a Pixel 6 AOSP ARM64 emulator, Android 14 / API 34. The app used the default live API at [dsfapi.dhammaschoolfoundation.org](https://dsfapi.dhammaschoolfoundation.org). English and Burmese were checked.

The APK was built with `flutter build apk --release --no-pub --target-platform android-arm64` and launched with `flutter run --release` using that APK. No API URL override was supplied. After the interrupted session, the same APK ran on a recreated Android 14 emulator for the remaining donation validation checks. The emulator remains open on Notifications, signed in as Release QA Test.

## Results

- [x] Pass means the stated case was exercised successfully.
- [ ] Partial means some checks passed and the remaining checks are listed.
- [ ] Fail means a visible problem was reproduced.
- [ ] Not run means the required live data or safe test conditions were unavailable.

These results follow the IDs in [MANUAL_TESTING.md](MANUAL_TESTING.md). The checklist records observed behavior and flags code-only findings explicitly.

## Findings to address

| Priority | Finding | Reproduction and evidence |
| --- | --- | --- |
| High | Android Back exits the app after switching a training section. | More → Student Teaching Videos → Middle → Android system Back. The launcher appears. The toolbar Back uses a fallback route. [Before](qa/release-2026-12-17/back-before.png) · [After](qa/release-2026-12-17/back-after.png). Section selection uses `context.go` in `training_collection_page.dart`. |
| High | The first publication opens an unrelated PDF. | More → Magazines & Journals → first Read. The list title is “ဓမ္မစကူးလ် ဂျာနယ် အတွဲ (၁)”, while the PDF starts “Advanced CSS Recording Outlines — Videos 6–13”. Reproduced twice. Check the live attachment for magazine ID 1. [List](qa/release-2026-12-17/pub-first.png) · [PDF](qa/release-2026-12-17/pub-read-3.png). |
| Medium | Leaving School Register is labeled “Log out”. | Enter draft details, tap Back, then “Log out”. The draft closes and the signed-in account remains signed in. Use a label such as “Discard and leave”. [Dialog](qa/release-2026-12-17/school-exit.png). |
| Medium | School Register says “Add another” while the button advances focus. | Open step 1 and tap “Add another”. It moves focus to the next field instead of adding a school. [Example](qa/release-2026-12-17/school-focus.png). |
| Medium | Validation messages mix languages. | In English Donate, enter an invalid phone and decimal amount and submit without a slip. Field errors appear in Burmese. In Burmese Create Account, existing validation errors remained in English after switching languages. [Donation example](qa/release-2026-12-17/donation-invalid-decimal.png). |
| Medium | System text size is ignored. | Set Android font scale to 1.7 and open Home. App text remains at its fixed scale. The app builder sets a fixed 1.25 text scaler. At a 720 × 1280 viewport the Home title truncates. [Large text](qa/release-2026-12-17/font-large.png) · [Narrow viewport](qa/release-2026-12-17/narrow.png). |
| Medium | Guest product sign-in loses the product context. | Open a product as a guest, tap Add to Cart, then sign in. The app returns to the Shop list; the user must reopen the product and add it again. |
| Medium | The five-second loading limit is not guaranteed. | With airplane mode on, Student Teaching Videos still showed a spinner at about 3 seconds. The bounded test exited before 5 seconds and restored networking. API timeouts are 10 seconds, the YouTube guard is 20 seconds, and PDF timeouts can be longer. A global five-second UI deadline was not observed. [Offline spinner](qa/release-2026-12-17/offline-student-3.png). |
| Low | Account menu says “Announcement” for Notifications. | More → Account → Announcement opens Notifications. Info → Announcements is a separate public content list. |
| Low | Order detail can wrap a field label awkwardly. | Open the QA order detail in English. “Township” wraps after “Townshi” on this viewport. |

The offline PDF reader did show an error and Retry promptly. Reopening after restoring connectivity loaded the PDF. [Offline error](qa/release-2026-12-17/pdf-offline-1.png) · [Online reopen](qa/release-2026-12-17/pdf-online-retry.png). Offline sign-in also displayed a clear error promptly. [Sign-in error](qa/release-2026-12-17/login-offline-1.png).

## Start, language and account

- [x] **M01 — Pass**. Fresh launch showed Burmese landing and opened Home.
- [x] **M02 — Pass**. Switched English/Burmese using the globe. English persisted on relaunch and account state remained intact.
- [ ] **M03 — Partial**. Switched language on Create Account. The entered email remained. Existing error messages did not translate, recorded above.
- [ ] **M04 — Partial**. Home, More, tabs and left/right Home–Shop swipes worked. Home background/resume, landscape and narrow viewport were checked. Training system Back failed after section switching.
- [x] **M05 — Pass**. Blank fields, invalid email, mismatched passwords and the existing QA email were rejected. The duplicate email was rejected by the live API.
- [x] **M06 — Pass**. Registered the QA account, viewed Profile and More, signed out and signed in again.
- [ ] **M07 — Partial**. Wrong password and offline sign-in showed errors. A valid retry and quick double tap reached the signed-in screen. Server request count was not inspected.
- [ ] **M08 — Partial**. Guest cart and inbox requested sign-in. Guest product add returned to the Shop list after sign-in. Relaunch restored the saved session.

## Public content and training

- [x] **M09 — Pass**. Home news, activity previews, public lists and detail pages loaded.
- [ ] **M10 — Partial**. Opened a news gallery and returned to the post. The live sample opened had one image. Multi-item and missing-media cases remain.
- [ ] **M11 — Partial**. Browsed the available posts and details. Missing records, offline post lists and multi-page duplication remain.
- [x] **M12 — Pass**. Student and Teacher collections switched among Primary, Middle and High School and showed the corresponding grades. System Back after a switch failed as noted above.
- [ ] **M13 — Partial**. A two-lesson course selected the right lesson, with Previous/Next disabled at the boundaries. A middle lesson was unavailable.
- [ ] **M14 — Partial**. YouTube lesson and player UI opened. Invalid links, empty courses and actual audio/video playback were not independently verified.
- [ ] **M15 — Not run**. No uploaded-video lesson was verified live. Code shows an unavailable fallback for non-YouTube media in `training_youtube_media.dart`.
- [ ] **M16 — Partial**. Guest School Register opened with today’s date and academic year 2026–2027. Entered school and representative details and selected a signature in a draft. The full draft was completed while signed in. No school submission was made.
- [ ] **M17 — Partial**. Added and removed class cards and navigated between steps. Negative counts and all value-retention combinations remain unverified. The draft initially had three blank class cards even after a class count of one was entered.
- [ ] **M18 — Partial**. Reached Review and tested the leave confirmation. The misleading “Log out” label is recorded above. No live school registration or interrupted submission was made.

## Media library

- [ ] **M19 — Fail**. Magazine and journal sections appeared, and PDF read and Android share opened. The first publication’s PDF did not match its title. [Evidence](qa/release-2026-12-17/pub-read-3.png).
- [ ] **M20 — Partial**. An offline PDF showed an error and Retry. After reconnecting, reopening loaded it. The Retry button itself and interrupted downloads remain unverified.
- [ ] **M21 — Partial**. Expanded Kindergarten songs and toggled play/pause and switched tracks. Audio output and other grades were not independently verified.
- [ ] **M22 — Partial**. Dhamma School Songs opened the YouTube player and showed a pause control. Invalid URLs and audible playback remain unverified.

## Shop, cart and orders

- [x] **M23 — Pass**. Searched for “pin”, filtered Bags, cleared filters and opened Achievement Certificate. Gallery and grade variants updated the displayed details.
- [ ] **M24 — Partial**. Guest Add to Cart requested sign-in. Adding a valid variant worked after sign-in. No live out-of-stock variant or above-stock request was tested.
- [x] **M25 — Pass**. Added G1 and G2 variants separately, changed quantities, checked subtotals and removed a line.
- [x] **M26 — Pass**. Canceling Clear Cart kept the items. Confirming cleared the cart and showed the empty state.
- [ ] **M27 — Not run**. A stock conflict requires a controlled inventory change. Live stock was not manually changed.
- [x] **M28 — Pass**. Empty checkout showed required-field errors. One clearly labeled QA order was submitted without payment and opened the payment-method screen.
- [ ] **M29 — Partial**. Payment methods could be selected and the submit button was disabled without a slip. No order payment slip was uploaded or submitted.
- [ ] **M30 — Partial**. Orders and the QA order detail displayed the order and status. Older pages, payment history and cross-account access remain untested.
- [x] **M31 — Pass**. Canceled the unpaid QA order. Detail showed Cancelled, the cancel action disappeared, and the G1 stock returned to 47 available.
- [ ] **M32 — Not run**. Requires a reviewer-rejected order payment and a replacement slip.
- [ ] **M33 — Not run**. No checkout request was deliberately interrupted because an uncertain live order could be duplicated.

## Donations and notifications

- [ ] **M34 — Partial**. Guest methods and copy worked. A guest draft’s name, amount and selected method survived sign-in. A preselected slip across sign-in was not verified.
- [ ] **M35 — Partial**. Blank, zero and decimal amounts, an invalid phone and a missing slip were blocked. A GIF and a 5.5 MB PNG were rejected by the picker validation. A non-image file was not selected. English field errors appeared in Burmese. [Zero](qa/release-2026-12-17/donation-zero.png) · [GIF rejection](qa/release-2026-12-17/donation-unsupported.png) · [Size rejection](qa/release-2026-12-17/donation-oversize.png).
- [ ] **M36 — Partial**. One clearly labeled no-payment QA slip created pending donation reference 4. Repeated submission was avoided on the live API.
- [ ] **M37 — Not run**. Unavailable methods, expired sessions, rate limits and uncertain donation retries require controlled conditions.
- [ ] **M38 — Partial**. Guest inbox requested sign-in. The QA account showed its donation notice after submission. A second account was not tested.
- [ ] **M39 — Partial**. Opened the pending notice, saw its reference and submitted slip, and observed the unread badge clear. Approved/rejected notices and older pages remain untested.
- [ ] **M40 — Not run**. Failed mark-read and concurrent account switching were not simulated.
- [ ] **M41 — Not run**. Approved donation certificates and gallery permission denial require an approved test record.
- [ ] **M42 — Not run**. Expired or untrusted certificate links and copy fallback were not exercised.

## Device and recovery

- [ ] **M43 — Partial**. The system picker opened, a QA image was selected, and a later picker was canceled. The Android photo picker did not request gallery permission, so denial was not tested.
- [ ] **M44 — Fail**. Home survived background/resume and landscape. Narrow Home truncated its title, and the fixed app text scaler ignored the larger system text setting. Other screens in landscape remain untested.
- [ ] **M45 — Partial**. Logout, protected-route sign-in and relaunch were tested. A server-expired session and switching between two accounts remain untested.
- [ ] **M46 — Not run**. Malformed external record links were not exercised.
- [ ] **M47 — Fail**. Language switching worked, but donation field errors remained Burmese in English and registration errors remained English in Burmese.

## Live records and reviewer action

- **Donation reference 4** is pending review under **Release QA Test**. The image and note clearly state that no payment was made. Please reject this QA record in the [admin panel](https://dsfapi.dhammaschoolfoundation.org/admin). No money was transferred.
- **Order DSF-20261217-XPQ6VG8W2H** was created with QA-only delivery details, then canceled. The app showed Cancelled and stock returned to its previous value.
- The **Release QA Test** account remains on the live API. No account deletion was available in the mobile UI.
- School registration submission, order payment submission, donation approval, certificate generation and second-account checks remain unverified. iOS was not tested.

## Test limits

The emulator’s network, display size, rotation and font settings were restored after the checks. Offline and slow-loading probes were bounded to roughly four seconds before leaving the screen or stopping the app. This does not establish a five-second bound for every request. Public API data limited coverage of missing, invalid and alternate-state records.
