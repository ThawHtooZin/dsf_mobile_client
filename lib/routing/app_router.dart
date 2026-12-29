import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../core/localization/translations.dart';
import '../core/navigation/main_tab_shell.dart';
import '../core/startup/landing_launch.dart';
import '../features/auth/presentation/providers/auth_state_provider.dart';
import '../features/auth/presentation/pages/register_page.dart';
import '../features/contact/presentation/pages/contact_page.dart';
import '../features/donations/presentation/pages/donate_page.dart';
import '../features/notifications/presentation/pages/notifications_page.dart';
import '../features/notifications/presentation/pages/notification_detail_page.dart';
import '../features/auth/presentation/pages/sign_in_page.dart';
import '../features/auth/presentation/pages/forgot_password_page.dart';
import '../features/auth/presentation/pages/profile_page.dart';
import '../features/ecommerce/presentation/pages/cart_page.dart';
import '../features/ecommerce/presentation/pages/checkout_page.dart';
import '../features/ecommerce/presentation/pages/item_detail_page.dart';
import '../features/ecommerce/presentation/pages/order_detail_page.dart';
import '../features/ecommerce/presentation/pages/orders_page.dart';
import '../features/ecommerce/presentation/pages/payment_page.dart';
import '../features/ecommerce/presentation/pages/shop_page.dart';
import '../features/home/presentation/pages/home_page.dart';
import '../features/media_library/presentation/pages/media_library_page.dart';
import '../features/landing/presentation/pages/landing_page.dart';
import '../features/more/presentation/pages/more_page.dart';
import '../features/school_registration/presentation/pages/school_registration_page.dart';
import '../features/media_library/domain/entities/media_models.dart';
import '../features/media_library/presentation/pages/publications_page.dart';
import '../features/media_library/presentation/pages/pdf_reader_page.dart';
import '../features/media_library/presentation/pages/grade_songs_page.dart';
import '../features/media_library/presentation/pages/dhamma_songs_page.dart';
import '../features/media_library/presentation/pages/song_video_page.dart';
import '../features/public_content/presentation/pages/announcement_detail_page.dart';
import '../features/public_content/presentation/pages/announcement_list_page.dart';
import '../features/public_content/presentation/pages/activity_detail_page.dart';
import '../features/public_content/presentation/pages/activity_list_page.dart';
import '../features/public_content/presentation/pages/tot_info_page.dart';
import '../features/public_content/presentation/pages/training_collection_page.dart';
import '../features/public_content/presentation/pages/training_course_page.dart';
import '../features/public_content/presentation/pages/training_lesson_page.dart';
import '../features/public_content/presentation/widgets/public_content_state_widgets.dart';

final appRouterProvider = Provider<GoRouter>((ref) {
  final router = GoRouter(
    initialLocation: ref.read(initialLocationProvider),
    errorBuilder: (context, state) => PublicContentScaffold(
      title: 'Currently unavailable',
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(tr('The requested content was not found.')),
              const SizedBox(height: 12),
              FilledButton(
                onPressed: () => MainTabs.home(context),
                child: Text(tr('Back to Home')),
              ),
            ],
          ),
        ),
      ),
    ),
    redirect: (context, state) {
      // Notice IDs are opaque strings. Other record routes use positive integers.
      final invalidRecordId = state.pathParameters.entries.any(
        (entry) =>
            entry.key != 'id' &&
            (int.tryParse(entry.value, radix: 10) ?? 0) < 1,
      );
      if (invalidRecordId) {
        throw GoException('Invalid record ID');
      }
      final location = state.matchedLocation;
      if (!_requiresSignIn(location)) return null;

      // Keep the requested destination on this sign-in URL only. Leaving
      // sign-in cancels the request without affecting later navigation.
      final signInLocation = Uri(
        path: '/sign-in',
        queryParameters: {'next': state.uri.toString()},
      ).toString();
      final authState = ref.read(authStateProvider);
      if (authState.isLoading) {
        return ref
            .read(authStateProvider.future)
            .then<String?>(
              (user) => user == null ? signInLocation : null,
              onError: (Object _) => signInLocation,
            );
      }
      return authState.hasError || authState.asData?.value == null
          ? signInLocation
          : null;
    },
    routes: [
      GoRoute(
        path: '/',
        name: 'landing',
        builder: (context, state) => const LandingPage(),
      ),
      StatefulShellRoute(
        builder: (context, state, navigationShell) => navigationShell,
        navigatorContainerBuilder: (context, navigationShell, children) =>
            MainTabShell(navigationShell: navigationShell, children: children),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: MainTabs.homePath,
                name: 'home',
                builder: (context, state) => const HomePage(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: MainTabs.shopPath,
                name: 'shop',
                builder: (context, state) => const ShopPage(),
              ),
            ],
          ),
        ],
      ),
      GoRoute(
        path: '/more',
        name: 'more',
        builder: (context, state) => const MorePage(),
      ),
      GoRoute(
        path: '/announcements',
        name: 'announcements',
        builder: (context, state) => const AnnouncementListPage(),
      ),
      GoRoute(
        path: '/announcements/:announcementId',
        name: 'announcement-detail',
        builder: (context, state) => AnnouncementDetailPage(
          announcementId: int.parse(state.pathParameters['announcementId']!),
        ),
      ),
      GoRoute(
        path: '/activities',
        name: 'activities',
        builder: (context, state) => const ActivityListPage(),
      ),
      GoRoute(
        path: '/activities/:activityId',
        name: 'activity-detail',
        builder: (context, state) => ActivityDetailPage(
          activityId: int.parse(state.pathParameters['activityId']!),
        ),
      ),
      GoRoute(
        path: '/training/school-registration',
        name: 'school-registration',
        builder: (context, state) => const SchoolRegistrationPage(),
      ),
      GoRoute(
        path: '/training/tot',
        name: 'training-tot',
        builder: (context, state) => const TotInfoPage(),
      ),
      GoRoute(
        path: '/training/student-videos',
        name: 'training-student-videos',
        builder: (context, state) => TrainingCollectionPage(
          collectionId: 'student',
          selectedSection: state.uri.queryParameters['section'] ?? 'primary',
        ),
      ),
      GoRoute(
        path: '/training/student-videos/:courseId',
        name: 'training-student-course',
        builder: (context, state) => TrainingCoursePage(
          collectionId: 'student',
          courseId: int.tryParse(state.pathParameters['courseId'] ?? '') ?? -1,
          section: state.uri.queryParameters['section'] ?? 'primary',
        ),
      ),
      GoRoute(
        path: '/training/student-videos/:courseId/lessons/:lessonId',
        name: 'training-student-lesson',
        builder: (context, state) => TrainingLessonPage(
          collectionId: 'student',
          courseId: int.tryParse(state.pathParameters['courseId'] ?? '') ?? -1,
          lessonId: int.tryParse(state.pathParameters['lessonId'] ?? '') ?? -1,
          section: state.uri.queryParameters['section'] ?? 'primary',
        ),
      ),
      GoRoute(
        path: '/training/teacher-videos',
        name: 'training-teacher-videos',
        builder: (context, state) => TrainingCollectionPage(
          collectionId: 'teacher',
          selectedSection: state.uri.queryParameters['section'] ?? 'primary',
        ),
      ),
      GoRoute(
        path: '/training/teacher-videos/:courseId',
        name: 'training-teacher-course',
        builder: (context, state) => TrainingCoursePage(
          collectionId: 'teacher',
          courseId: int.tryParse(state.pathParameters['courseId'] ?? '') ?? -1,
          section: state.uri.queryParameters['section'] ?? 'primary',
        ),
      ),
      GoRoute(
        path: '/training/teacher-videos/:courseId/lessons/:lessonId',
        name: 'training-teacher-lesson',
        builder: (context, state) => TrainingLessonPage(
          collectionId: 'teacher',
          courseId: int.tryParse(state.pathParameters['courseId'] ?? '') ?? -1,
          lessonId: int.tryParse(state.pathParameters['lessonId'] ?? '') ?? -1,
          section: state.uri.queryParameters['section'] ?? 'primary',
        ),
      ),
      GoRoute(
        path: '/media',
        name: 'media-library',
        builder: (context, state) => const MediaLibraryPage(),
      ),
      GoRoute(
        path: '/media/publications',
        name: 'media-publications',
        builder: (context, state) => const PublicationsPage(),
      ),
      GoRoute(
        path: '/media/publications/read',
        name: 'media-publication-reader',
        builder: (context, state) => PdfReaderPage(
          publication: state.extra is Publication
              ? state.extra as Publication
              : null,
        ),
      ),
      GoRoute(
        path: '/media/grade-songs',
        name: 'media-grade-songs',
        builder: (context, state) => const GradeSongsPage(),
      ),
      GoRoute(
        path: '/media/dhamma-songs',
        name: 'media-dhamma-songs',
        builder: (context, state) => const DhammaSongsPage(),
      ),
      GoRoute(
        path: '/media/dhamma-songs/video',
        name: 'media-song-video',
        builder: (context, state) => SongVideoPage(
          song: state.extra is DhammaSong ? state.extra as DhammaSong : null,
        ),
      ),
      GoRoute(
        path: '/donate',
        name: 'donate',
        builder: (context, state) => const DonatePage(),
      ),
      GoRoute(
        path: '/contact-us',
        name: 'contact-us',
        builder: (context, state) => const ContactPage(),
      ),
      GoRoute(
        path: '/notifications',
        name: 'notifications',
        builder: (context, state) => const NotificationsPage(),
      ),
      GoRoute(
        path: '/notifications/:id',
        name: 'notification-detail',
        builder: (context, state) =>
            NotificationDetailPage(id: state.pathParameters['id']!),
      ),
      GoRoute(
        path: '/sign-in',
        name: 'sign-in',
        builder: (context, state) => const SignInPage(),
      ),
      GoRoute(
        path: '/forgot-password',
        name: 'forgot-password',
        builder: (context, state) =>
            ForgotPasswordPage(next: state.uri.queryParameters['next']),
      ),
      GoRoute(
        path: '/register',
        name: 'register',
        builder: (context, state) => const RegisterPage(),
      ),
      GoRoute(
        path: '/profile',
        name: 'profile',
        builder: (context, state) => const ProfilePage(),
      ),
      GoRoute(
        path: '/shop/items/:itemId',
        name: 'item-detail',
        builder: (context, state) =>
            ItemDetailPage(itemId: int.parse(state.pathParameters['itemId']!)),
      ),
      GoRoute(
        path: '/cart',
        name: 'cart',
        builder: (context, state) => const CartPage(),
      ),
      GoRoute(
        path: '/checkout',
        name: 'checkout',
        builder: (context, state) => const CheckoutPage(),
      ),
      GoRoute(
        path: '/payment/:orderId',
        name: 'payment',
        builder: (context, state) =>
            PaymentPage(orderId: int.parse(state.pathParameters['orderId']!)),
      ),
      GoRoute(
        path: '/orders',
        name: 'orders',
        builder: (context, state) => const OrdersPage(),
      ),
      GoRoute(
        path: '/orders/:orderId',
        name: 'order-detail',
        builder: (context, state) => OrderDetailPage(
          orderId: int.parse(state.pathParameters['orderId']!),
        ),
      ),
    ],
  );

  ref.listen(authStateProvider, (previous, next) => router.refresh());
  ref.onDispose(router.dispose);
  return router;
});

bool _requiresSignIn(String location) {
  return location == '/cart' ||
      location == '/profile' ||
      location == '/notifications' ||
      location.startsWith('/notifications/') ||
      location == '/training/school-registration' ||
      location == '/checkout' ||
      location == '/orders' ||
      location.startsWith('/orders/') ||
      location.startsWith('/payment/');
}
