# Navigation and design standard

## Main tabs

Home and Shop share a `StatefulShellRoute`. Selecting a tab or swiping between
them slides the content in the direction of travel. Each tab retains its state,
including its scroll position and Shop filters. Switching tabs does not add a
page to the Back stack. System Back from Shop returns to Home. Back from Home
uses the platform's normal root behavior.

Both tabs use the green app bar style and have no Back arrow. The bottom bar
highlights the selected tab. More opens as a page above the current tab when
selected or when swiping left from Shop. Swiping right on More returns to the
previous tab.

## Pages and Back

Open a detail, list or form with `PageLinks.open`. The page enters from the
right. Toolbar and system Back pop it to reveal the previous page as it slides
right. Secondary pages hide the bottom navigation bar and keep a toolbar Back
button. Use `PageBack` and `PageBackScope` for screens that need a fallback when
opened directly. A direct link has no previous page to reveal, so the fallback
goes to the screen specified by the feature.

Change filters, sections and selections in widget or provider state. When a
selection identifies a different record and its URL must change, use
`context.replace` to preserve the page underneath. Use `go` for a destination
that intentionally replaces the current route stack, such as after sign-in.
Dialogs use the normal Flutter dialog and Navigator APIs.

## Links

`PageLinks.open` accepts internal paths and pushes them through GoRouter.
Home and Shop paths switch the main tab instead.
`launchExternalWebLink` opens HTTP and HTTPS links in the platform browser.
Features must apply any additional trust rules before opening a URL. Notice
links, for example, must match the API origin and retain their copy fallback.

## Typography and motion

`DsfTheme` defines the app bar style, text theme and page transitions.
`DsfTypography` provides shared sizes for labels, captions, body text and headings.
Use theme text styles for new UI and let Flutter apply the device text scale. Avoid
overriding `MediaQuery` with a fixed text scale. Allow labels to wrap or scroll
when space is limited.

The tab transition respects the device's reduced motion setting. Standard page
transitions use Flutter's horizontal Cupertino transition on Android and iOS.

## Where to make changes

- `lib/routing/app_router.dart` defines routes and authentication redirects.
- `lib/core/navigation/` contains tab, Back and link behavior.
- `lib/core/theme/dsf_theme.dart` defines shared visual styles and transitions.
- Feature screens own their content, fallback destinations and link trust rules.
