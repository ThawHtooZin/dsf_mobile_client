# Mobile app manual testing

Use Android and iOS devices or emulators connected to a staging Laravel API. Use test accounts and fake slips. Do not send real payments or donations.

## Setup

- Run `flutter pub get`, then `flutter run` from the app directory. Set `API_BASE_URL` and `AUTH_ORIGIN` with `--dart-define` when the defaults do not match the staging environment. Configure Sanctum stateful domains and HTTPS on the API.
- Prepare two public accounts, active/inactive posts, multi-file galleries, published/unpublished courses, PDFs, grade audio, YouTube songs, products with multiple variants and an out-of-stock item.
- Prepare available/unavailable payment methods, orders in different states, pending/approved/rejected donations and signed certificate links. Use the dashboard to review test records.
- Have a valid signature image, JPG/PNG slips, an oversized file and a non-image file ready. Test on a narrow screen and with larger system text.
- Record the case ID, device, OS, actual result and evidence. For offline cases, disable connectivity and restore it before retrying.

## Start, language and account

| ID | Steps | Expected |
| --- | --- | --- |
| M01 | Launch on a fresh install. Wait for the landing animation and continue. | Burmese is the default. Landing fits the screen and opens Home. |
| M02 | Use the globe in the Home app bar. Select English, navigate, relaunch, then select Burmese. | Labels update and the choice survives relaunch. Account state remains unchanged. |
| M03 | Return from a form to Home and switch language. Reopen the form. | The globe appears only on Home. Visible labels use the selected language. API content may remain in its original language. |
| M04 | Open Home shortcuts, More and the bottom tabs. Swipe between Home and Shop. Use Back from each destination. | Correct pages open. Navigation remains usable with large text and safe-area insets. |
| M05 | Register with missing fields, invalid email, mismatched passwords and an existing email. | Field errors appear and no invalid account is created. |
| M06 | Sign in or register from the profile card at the top of More. Sign out from the same card. | The card shows the signed-in name and returns to guest actions after sign-out. |
| M07 | Try an incorrect password and a network failure. Retry with valid credentials. | Errors are clear. Repeated taps do not submit concurrently. |
| M08 | As a guest, open Cart or Orders, then sign in. Restart with the saved session. | Protected access requests sign-in and returns to the intended destination. Session restoration works. |

## Public content and training

| ID | Steps | Expected |
| --- | --- | --- |
| M09 | Browse Home news and activity previews. Open Activities and Announcements from More. | Announcements appears directly below Activities. Both lists open and empty states remain readable. |
| M10 | Open a post with multiple images/videos. Open the gallery, move between items and return. | Correct item opens and navigation preserves the selected post. Missing media shows a fallback. |
| M11 | Load more posts, open a missing record and simulate an offline list request. | Pages do not duplicate records. Missing content and retryable failures are distinct. |
| M12 | Open ToT, Student Teaching Videos and Teacher Training Videos. Switch Primary, Middle and High. | Courses match the selected collection and section. Empty sections have a clear state. |
| M13 | Open a course and select lessons. Use previous/next at the first, middle and last lesson. | Correct title, position and lesson list appear. Boundary controls are disabled. |
| M14 | Play a valid YouTube lesson. Try an invalid link and a course with no lessons. | Valid video plays. Invalid media and empty courses show fallbacks. |
| M15 | Open a backend-uploaded lesson video. | Mobile currently shows an unavailable fallback. Record this as a known playback gap. |
| M16 | Check More as a guest, then sign in and open School Registration. Check the date/year, leave required fields blank, then enter school and representative details with a signature. | Guests cannot access registration. Date defaults to today, year is 2026–2027, validation blocks incomplete input and signature preview appears. |
| M17 | Edit class cards, add/remove a card, enter negative counts, go back and forward. | Existing values and order remain. Invalid counts are rejected. |
| M18 | Review and submit valid school data. Simulate an interrupted response and retry unchanged. Test leaving a draft. | Receipt appears once per request key. Retry preserves data. Leaving a changed draft asks for confirmation. |

## Media library

| ID | Steps | Expected |
| --- | --- | --- |
| M19 | Open Media Library and Magazines & Journals. Check magazine/journal sections. Read a PDF, return, then download/share it. | Correct issue opens and the system share/save flow appears. Missing covers use a placeholder. |
| M20 | Disable network during PDF loading or download. Restore and retry. | Clear failure and retry appear. No false success is shown. |
| M21 | Open Songs by Grade. Expand a grade, play/pause a track, switch tracks and grades. | Correct audio plays, previous playback stops when switching, and errors are visible. |
| M22 | Open Dhamma School Songs and play a valid video. Test a record with an invalid URL. | Valid videos open. Invalid sources are excluded or show a fallback. |

## Shop, cart and orders

| ID | Steps | Expected |
| --- | --- | --- |
| M23 | Search Shop, select categories, clear search and open a product. Select variants and gallery images. | Matching products appear. Price, stock and images follow the selected variant. |
| M24 | Try an out-of-stock variant and quantity above stock. Add a valid variant as a guest, then sign in and add it. | Invalid purchase is blocked. Guest is prompted to sign in. A successful add updates the cart badge. |
| M25 | Add two variants of one product. Open Cart and change each quantity, then remove one. | Lines remain independent. Totals and badge match the server response. |
| M26 | Cancel the clear-cart confirmation, then confirm it. Reopen Cart. | Cancel preserves items. Confirm clears the cart and shows the empty state. |
| M27 | Change stock in the test dashboard before updating a cart line or checking out. | Server conflict is shown. Refresh reflects available stock; no invalid order is created. |
| M28 | Start checkout with missing delivery fields. Complete name, phone, address and township and submit. | Validation blocks incomplete input. Valid checkout creates a pending-payment order. |
| M29 | Select an available payment method, attach an invalid file, then a valid slip. Submit. | Invalid input is rejected. Successful payment is submitted for review. |
| M30 | Browse Orders and load older pages. Open an order and view payment history/slip. Sign in as the second user. | Correct orders and statuses display. The second user cannot access the first user’s order. |
| M31 | Cancel an eligible order, then inspect an ineligible order. | Eligible cancellation is confirmed and stock is restored. Ineligible cancellation is unavailable or rejected. |
| M32 | Have the reviewer reject a payment. Open its reason and submit a replacement slip. | Replacement is available for the rejected order. Previous attempt remains visible. |
| M33 | Disconnect during a cart or checkout request, then reconnect. Check Orders before retrying checkout. | Error is visible. Server state is reconciled before a second order is attempted. |

## Donations and notifications

| ID | Steps | Expected |
| --- | --- | --- |
| M34 | Open Donate as a guest. View methods, copy an account number and fill the form. Choose sign-in and return. | Available details can be copied. Draft and slip remain after authentication. |
| M35 | Try blank, zero or fractional amounts, invalid phone and missing/oversized/non-image slips. | Field errors appear. Invalid submissions are blocked. |
| M36 | Choose an available method and valid JPG/PNG slip. Submit once, then tap repeatedly while busy. | One pending receipt is shown. Duplicate submission is prevented. |
| M37 | Test an unavailable method, expired session, rate limit and interrupted response. Retry unchanged where offered. | Recovery guidance is visible. Unchanged uncertain retries reuse the request key. |
| M38 | Open Notifications from the Home bell while signed out, then sign in. | Sign-in returns to the inbox. Only the current account’s notices appear. |
| M39 | Open unread pending, approved and rejected notices. Refresh and load older pages. | Read state updates after success, badge counts update, and older pages do not duplicate. Status and rejection reason match the review. |
| M40 | Fail a mark-read request and retry. Switch accounts while an inbox request is pending. | Failed reads remain unread. No notices from the previous account appear. |
| M41 | Open an approved notice. Preview and save the Burmese and English certificates. Deny gallery permission once. | Correct language is shown. Save succeeds or reports permission failure clearly. |
| M42 | Try an expired or untrusted certificate link. Test the copy-link fallback when opening a trusted link fails. | Untrusted links do not open. A clear recovery action is offered where available. |

## Device and recovery checks

| ID | Steps | Expected |
| --- | --- | --- |
| M43 | Deny photo permission, reopen the picker and choose an allowed file. Cancel the picker once. | Denial/cancel does not crash or erase unrelated form fields. |
| M44 | Background and resume during a request. Rotate or use a narrow viewport with large text. | Screen remains usable. Loading and retry states are clear and controls remain reachable. |
| M45 | Expire the session, then open a protected page. Log out and reopen it. | Authentication is requested. Private data is cleared when the account changes. |
| M46 | Open malformed record routes where deep links are supported. Use Back from error screens. | Recoverable not-found state appears without a crash. |
| M47 | Switch languages from the Home app bar and inspect errors, empty states and forms in both languages. | Labels and messages are understandable. Record missing translations and clipping. |

## Reporting

Record the route, device/OS, language, account state and steps to reproduce. Remove personal data from screenshots. Verify receipts, stock and duplicate prevention against the staging dashboard.
