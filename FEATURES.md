# Mobile app feature inventory

Flutter app using Riverpod, GoRouter and Dio. Routes live in `lib/routing/app_router.dart`. The app uses the same Laravel API as the website.

## Navigation, language and account

| Feature | Actions and cases |
| --- | --- |
| Landing | View the animated introduction and continue to Home. Layout supports narrow screens and larger text. |
| Home | Open Donate, Shop, ToT and Media shortcuts. Browse news, activity and shop previews. Open linked content, shop details or the notification inbox. Swipe between Home and Shop. |
| More | Open Learn, Training, Shop, Account and Info destinations. Account entries and order visibility reflect the session. Cart and unread notice badges reflect available state. |
| Language | Choose Burmese or English using the globe selector. Burmese is the first-launch default. The device stores the choice independently of sign-in. API content keeps its original text unless translations are supplied. |
| Register and sign in | Create an account with confirmed password or sign in with email/password. Show field and network errors. Restore protected destinations after sign-in where supported. |
| Profile and logout | View the signed-in name and email. Sign out to end the session. Session cookies use secure device storage. |

## Public content and training

| Feature | Actions and cases |
| --- | --- |
| Announcements | Browse paginated public posts, open details and inspect text and media. Retry failures or return to the list. |
| Activities | Browse paginated activities, open details and view image/video galleries. Missing media has a fallback. |
| ToT information | Read the introduction and open student teaching or teacher training collections. |
| Training collections | Select Primary, Middle or High, browse courses and open ordered lessons. Select a lesson or use previous/next. YouTube playback validates the source. Uploaded-video playback is currently unavailable in this screen. |
| School Registration | As a guest or signed-in user, enter school details, representative and signature. Add/remove class cards, review and submit. Validation, back navigation, discard confirmation, receipt and retry are supported. |

## Media

| Feature | Actions and cases |
| --- | --- |
| Media Library | Open Magazines & Journals, Songs by Grade or Dhamma School Songs. |
| Magazines & Journals | Browse published issues, open the PDF reader and use Download PDF to save/share. Retry failed preview or file retrieval. |
| Songs by Grade | Expand a grade, select a track, play/pause and switch tracks. Playback errors are shown. |
| Dhamma School Songs | Browse published songs with valid YouTube IDs and open the video player. Invalid URLs are skipped. |

## Commerce and donations

| Feature | Actions and cases |
| --- | --- |
| Shop | Browse API products, search, filter by category and open item details. Select variant buttons, images and quantity. Unavailable stock prevents purchase. |
| Cart | Sign in when required. Add variants, change quantities, remove lines and clear with confirmation. Show server-confirmed totals and handle stock conflicts. |
| Checkout | Enter delivery details and create an order from the cart. Continue to payment, select an active method and attach a slip. |
| Orders | View paginated orders and details, inspect payment history/slips, cancel eligible orders and resubmit rejected payments. Access is limited to the current account. |
| Donate | View payment methods and copy account details. Enter name, phone if desired, amount and message if desired. Attach a JPG/PNG slip. Guests can sign in and return to the draft. Submit explicitly and receive a pending receipt. |
| Donation retry | Prevent duplicate taps. Uncertain responses retain the request key for retry. Validation, unavailable methods and rate limits have recovery states. |

## Notifications

| Feature | Actions and cases |
| --- | --- |
| Inbox | Open from the home bell or More. Sign in if needed. Refresh, load older pages and view unread indicators. |
| Notice detail | Open a pending, approved or rejected donation notice. Mark unread notices read after a successful request. View rejection reasons and available slip links. |
| Certificate | For approved donations, choose Burmese or English preview/download links. Only trusted signed links are opened. Copy link is available as a fallback when opening fails. |

## Boundaries and verification

- The app has no management dashboard or public content editing actions.
- Configure `API_BASE_URL` and `AUTH_ORIGIN` as HTTP(S) origins when overriding defaults. Session authentication depends on backend stateful-domain configuration.
- Run `flutter analyze` and `flutter test` here. Device checks for media, file pickers, secure storage and links remain important. See [Manual testing](MANUAL_TESTING.md).

## Customer data actions

| Data | Mobile actions |
| --- | --- |
| Account | Register, read profile, sign in and out. No profile editing or deletion screen. |
| Cart | Add, read, change quantity, remove and clear. |
| Orders and payments | Create through checkout, read history, cancel eligible orders and resubmit rejected payments. No order deletion. |
| Donations and school records | Submit and view the receipt. No customer edit/delete after submission. |
| Notifications | Read owned notices and mark them read. No delete action. |
| Published content | Browse, play or download supported media. Editing belongs to the management dashboard. |
