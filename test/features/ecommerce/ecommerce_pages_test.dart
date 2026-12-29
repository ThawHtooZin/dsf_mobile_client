import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:dhamma_school_foundation/core/localization/translations.dart';
import 'package:dhamma_school_foundation/core/theme/dsf_theme.dart';
import 'package:dhamma_school_foundation/features/ecommerce/domain/entities/commerce_models.dart'
    hide OrdersPage;
import 'package:dhamma_school_foundation/features/ecommerce/domain/failures/commerce_failure.dart';
import 'package:dhamma_school_foundation/features/ecommerce/ecommerce_dependencies.dart';
import 'package:dhamma_school_foundation/features/auth/domain/entities/auth_user.dart';
import 'package:dhamma_school_foundation/features/auth/presentation/providers/auth_state_provider.dart';
import 'package:dhamma_school_foundation/features/ecommerce/presentation/pages/cart_page.dart';
import 'package:dhamma_school_foundation/features/ecommerce/presentation/pages/checkout_page.dart';
import 'package:dhamma_school_foundation/features/ecommerce/presentation/pages/item_detail_page.dart';
import 'package:dhamma_school_foundation/features/ecommerce/presentation/pages/order_detail_page.dart';
import 'package:dhamma_school_foundation/features/ecommerce/presentation/pages/orders_page.dart';
import 'package:dhamma_school_foundation/features/ecommerce/presentation/pages/payment_page.dart';
import 'package:dhamma_school_foundation/features/ecommerce/presentation/pages/shop_page.dart';
import 'package:dhamma_school_foundation/features/ecommerce/presentation/providers/ecommerce_providers.dart';
import 'package:dhamma_school_foundation/features/ecommerce/presentation/widgets/payment_slip_picker.dart';
import 'package:dhamma_school_foundation/features/ecommerce/presentation/widgets/ecommerce_widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import 'ecommerce_test_support.dart';
import '../../support/responsive_test_helpers.dart';

void main() {
  testWidgets('Item detail selects the variant price and sends its ID', (
    tester,
  ) async {
    const item = ShopItem(
      id: 8,
      name: 'Textbook',
      category: 'Books',
      description: null,
      price: 3500,
      imageUrl: '',
      maxStock: 4,
      optionGroups: {
        'Grade': {'G1': null, 'G2': null, 'G3': null},
      },
      variants: [
        ShopVariant(
          id: 21,
          optionValues: {'Grade': 'G1'},
          price: 3500,
          stock: 4,
          isActive: true,
          isDefault: true,
          images: [],
        ),
        ShopVariant(
          id: 22,
          optionValues: {'Grade': 'G2'},
          price: 5000,
          stock: 2,
          isActive: true,
          isDefault: false,
          images: [],
        ),
        ShopVariant(
          id: 23,
          optionValues: {'Grade': 'G3'},
          price: 6000,
          stock: 0,
          isActive: true,
          isDefault: false,
          images: [],
        ),
      ],
    );
    final repository = FakeEcommerceRepository(items: const [item]);
    await _pumpPage(tester, const ItemDetailPage(itemId: 8), repository);
    expect(find.text('3,500 MMK'), findsOneWidget);
    await tester.tap(find.text('G2'));
    await tester.pumpAndSettle();
    expect(find.text('5,000 MMK'), findsOneWidget);
    expect(find.text('2 available'), findsOneWidget);
    final unavailable = tester.widget<OutlinedButton>(
      find.widgetWithText(OutlinedButton, 'G3'),
    );
    expect(unavailable.onPressed, isNull);
    await tester.scrollUntilVisible(
      find.text('Add to Cart'),
      250,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text('Add to Cart'));
    await tester.pumpAndSettle();
    expect(repository.addedVariantId, 22);
  });

  testWidgets('Cart badge animates changes unless motion is disabled', (
    tester,
  ) async {
    Widget badgeApp(int count, {required bool disableAnimations}) {
      return MaterialApp(
        home: MediaQuery(
          data: MediaQueryData(disableAnimations: disableAnimations),
          child: Scaffold(
            body: CartBadgeButton(count: count, onPressed: () {}),
          ),
        ),
      );
    }

    await tester.pumpWidget(badgeApp(1, disableAnimations: false));
    var switcher = tester.widget<AnimatedSwitcher>(
      find.byType(AnimatedSwitcher),
    );
    expect(switcher.duration, const Duration(milliseconds: 220));

    await tester.pumpWidget(badgeApp(2, disableAnimations: false));
    await tester.pump(const Duration(milliseconds: 110));
    expect(find.text('2'), findsOneWidget);
    await tester.pumpAndSettle();

    await tester.pumpWidget(badgeApp(3, disableAnimations: true));
    switcher = tester.widget<AnimatedSwitcher>(find.byType(AnimatedSwitcher));
    expect(switcher.duration, Duration.zero);
  });

  testWidgets(
    'Shop supports search, stock-limited quantity, and confirmed add',
    (tester) async {
      final repository = FakeEcommerceRepository();
      await _pumpPage(tester, const ShopPage(), repository);

      expect(find.text('Grade 1 Core Textbook'), findsOneWidget);
      await tester.enterText(
        find.byKey(const ValueKey('shop-search-field')),
        'not in catalog',
      );
      await tester.pumpAndSettle();
      expect(find.text('No products found'), findsOneWidget);

      await tester.tap(find.byTooltip('Clear search'));
      await tester.pumpAndSettle();
      for (var count = 1; count < testShopItem.maxStock; count++) {
        await tester.tap(find.byTooltip('Increase quantity'));
        await tester.pumpAndSettle();
      }
      await tester.pumpAndSettle();
      expect(find.text('${testShopItem.maxStock}'), findsOneWidget);
      final increaseButton = find.ancestor(
        of: find.byTooltip('Increase quantity'),
        matching: find.byType(IconButton),
      );
      expect(tester.widget<IconButton>(increaseButton).onPressed, isNull);

      await tester.tap(find.text('Add to Cart'));
      await tester.pumpAndSettle();
      expect(repository.addedItemId, testShopItem.id);
      expect(repository.addedQuantity, testShopItem.maxStock);
      expect(find.text('Added to your cart.'), findsOneWidget);
    },
  );

  testWidgets('Shop selects a green pill and scrolls it toward the left', (
    tester,
  ) async {
    addTearDown(() => resetResponsiveTestViewport(tester));
    const viewport = Size(360, 800);
    await _pumpPage(
      tester,
      const ShopPage(),
      FakeEcommerceRepository(),
      viewport: viewport,
      mediaQueryData: const MediaQueryData(size: viewport),
      shopCategories: [
        for (var id = 1; id <= 8; id++)
          ShopCategory(id: id, name: 'Category $id'),
      ],
    );

    final strip = find.byKey(const ValueKey('shop-category-scroll'));
    final category = find.widgetWithText(ChoiceChip, 'Category 2');
    final all = find.widgetWithText(ChoiceChip, 'All');
    expect(tester.widget<ChoiceChip>(all).selected, isTrue);

    final visibleCategory = tester
        .getRect(category)
        .intersect(tester.getRect(strip));
    await tester.tapAt(visibleCategory.center);
    await tester.pumpAndSettle();

    final selected = tester.widget<ChoiceChip>(category);
    expect(selected.selected, isTrue);
    expect(selected.selectedColor, DsfColors.primary);
    expect(selected.labelStyle?.color, Colors.white);
    expect(tester.widget<ChoiceChip>(all).selected, isFalse);
    expect(
      tester.widget<SingleChildScrollView>(strip).controller!.offset,
      greaterThan(0),
    );
    expect(
      tester.getRect(category).left - tester.getRect(strip).left,
      lessThan(32),
    );

    tester.widget<ChoiceChip>(all).onSelected!(true);
    await tester.pumpAndSettle();
    expect(tester.widget<SingleChildScrollView>(strip).controller!.offset, 0);
    expect(tester.widget<ChoiceChip>(all).selected, isTrue);
  });

  testWidgets('Shop displays retry and empty states instead of mock products', (
    tester,
  ) async {
    final repository = FakeEcommerceRepository(items: const []);
    await _pumpPage(tester, const ShopPage(), repository, shopItems: const []);
    expect(find.text('Shop is empty'), findsOneWidget);
    expect(find.text('Grade 1 Core Textbook'), findsNothing);

    await _pumpPage(
      tester,
      const ShopPage(),
      repository,
      shopItemsError: StateError('offline'),
    );
    expect(find.text('Retry'), findsOneWidget);
    expect(find.textContaining('offline'), findsNothing);
  });

  testWidgets('Item Detail disables purchase when the API reports no stock', (
    tester,
  ) async {
    const unavailableItem = ShopItem(
      id: 8,
      name: 'Core Textbook',
      category: 'Textbooks',
      description: null,
      price: 3500,
      imageUrl: '',
      maxStock: 0,
    );
    await _pumpPage(
      tester,
      const ItemDetailPage(itemId: 8),
      FakeEcommerceRepository(items: const [unavailableItem]),
      shopItem: unavailableItem,
    );

    expect(find.text('Currently unavailable'), findsOneWidget);
    expect(
      tester
          .getSemantics(find.text('Add to Cart'))
          .getSemanticsData()
          .flagsCollection
          .isEnabled,
      isFalse,
    );
  });

  testWidgets('Cart confirms mutations and renders the server empty state', (
    tester,
  ) async {
    final repository = FakeEcommerceRepository(initialCart: testCart);
    await _pumpPage(
      tester,
      const CartPage(),
      repository,
      initialCart: testCart,
    );

    expect(find.text('7,000 MMK'), findsNWidgets(2));
    await tester.tap(find.byTooltip('Increase quantity'));
    await tester.pumpAndSettle();
    expect(repository.cart.items.single.quantity, 3);
    expect(repository.cart.subtotal, 10500);

    await tester.tap(find.byTooltip('Remove Grade 1 Core Textbook'));
    await tester.pumpAndSettle();
    expect(find.text('Your cart is empty'), findsOneWidget);
    expect(repository.cart.items, isEmpty);
  });

  testWidgets('Shop keeps the blurred cart summary and action on one row', (
    tester,
  ) async {
    const cart = Cart(
      id: 1,
      items: [
        CartLine(
          itemId: 8,
          name: 'Textbook',
          category: 'Books',
          imageUrl: 'https://example.test/textbook.jpg',
          isActive: true,
          maxStock: 4,
          unitPrice: 3500,
          quantity: 2,
          subtotal: 7000,
        ),
      ],
      subtotal: 7000,
    );
    addTearDown(() => resetResponsiveTestViewport(tester));
    await _pumpPage(
      tester,
      const ShopPage(),
      FakeEcommerceRepository(initialCart: cart),
      initialCart: cart,
      viewport: const Size(320, 640),
    );

    expect(find.byType(ImageFiltered), findsOneWidget);
    final summary = find.textContaining('7,000 MMK');
    final action = find.widgetWithText(FilledButton, 'View Cart');
    expect(summary, findsOneWidget);
    expect(action, findsOneWidget);
    expect(
      tester.getRect(summary).right,
      lessThan(tester.getRect(action).left),
    );
    expect(
      (tester.getCenter(summary).dy - tester.getCenter(action).dy).abs(),
      lessThan(32),
    );
  });

  testWidgets('Cart refreshes confirmed data and surfaces mutation conflicts', (
    tester,
  ) async {
    final repository = FakeEcommerceRepository(initialCart: testCart)
      ..cartMutationError = const CommerceFailure(
        message: 'Only 2 items are available.',
        statusCode: 422,
      );
    await _pumpPage(
      tester,
      const CartPage(),
      repository,
      initialCart: testCart,
    );

    await tester.tap(find.byTooltip('Increase quantity'));
    await tester.pumpAndSettle();
    expect(find.text('Only 2 items are available.'), findsOneWidget);
    expect(repository.cart.items.single.quantity, 2);
  });

  testWidgets('Cart renders loading and retryable error states', (
    tester,
  ) async {
    final repository = FakeEcommerceRepository();
    final cartCompleter = Completer<Cart>();
    await tester.pumpWidget(
      ProviderScope(
        key: UniqueKey(),
        overrides: [
          ecommerceRepositoryProvider.overrideWithValue(repository),
          cartStateProvider.overrideWith(
            () => _PendingCartController(cartCompleter.future),
          ),
        ],
        child: const MaterialApp(home: CartPage()),
      ),
    );
    await tester.pump();
    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    cartCompleter.complete(const Cart.empty());
    await tester.pumpAndSettle();
    expect(find.text('Your cart is empty'), findsOneWidget);

    await tester.pumpWidget(
      ProviderScope(
        key: UniqueKey(),
        overrides: [
          ecommerceRepositoryProvider.overrideWithValue(repository),
          cartStateProvider.overrideWith(_FailedCartController.new),
        ],
        child: const MaterialApp(home: CartPage()),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Cart service is unavailable.'), findsOneWidget);

    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();
    expect(find.text('Your cart is empty'), findsOneWidget);
  });

  testWidgets('Cart requires confirmation before clearing server items', (
    tester,
  ) async {
    final repository = FakeEcommerceRepository(initialCart: testCart);
    await _pumpPage(
      tester,
      const CartPage(),
      repository,
      initialCart: testCart,
    );

    await tester.tap(find.text('Clear Cart'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Keep Cart'));
    await tester.pumpAndSettle();
    expect(repository.cart.items, hasLength(1));

    await tester.tap(find.text('Clear Cart'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Clear Cart'));
    await tester.pumpAndSettle();
    expect(repository.cart.items, isEmpty);
    expect(find.text('Your cart is empty'), findsOneWidget);
  });

  testWidgets('Checkout validates delivery fields before creating an order', (
    tester,
  ) async {
    final repository = FakeEcommerceRepository(initialCart: testCart);
    await _pumpPage(
      tester,
      const CheckoutPage(),
      repository,
      initialCart: testCart,
    );

    await tester.drag(find.byType(ListView), const Offset(0, -350));
    await tester.pumpAndSettle();
    final submitOrder = find.textContaining('Submit Order');
    await tester.ensureVisible(submitOrder);
    await tester.tap(submitOrder);
    await tester.pumpAndSettle();

    expect(find.text('Delivery Name is required.'), findsOneWidget);
    expect(repository.checkoutCalls, 0);
  });

  testWidgets('Checkout reports stock conflicts and retains cart contents', (
    tester,
  ) async {
    final repository = FakeEcommerceRepository(initialCart: testCart)
      ..checkoutError = const CommerceFailure(
        message: 'Inventory changed. Review your cart and try again.',
        statusCode: 422,
      );
    await _pumpPage(
      tester,
      const CheckoutPage(),
      repository,
      initialCart: testCart,
    );
    await _enterDeliveryDetails(tester);
    FocusManager.instance.primaryFocus?.unfocus();
    await tester.pumpAndSettle();
    await tester.drag(find.byType(ListView), const Offset(0, -350));
    await tester.pumpAndSettle();
    final submitOrder = find.textContaining('Submit Order');
    await tester.ensureVisible(submitOrder);
    await tester.tap(submitOrder);
    await tester.pumpAndSettle();

    expect(repository.checkoutCalls, 1);
    expect(repository.cart.items, hasLength(1));
    expect(
      find.text('Inventory changed. Review your cart and try again.'),
      findsOneWidget,
    );
  });

  testWidgets(
    'Checkout disables repeat submission while a request is pending',
    (tester) async {
      final checkoutGate = Completer<void>();
      final repository = FakeEcommerceRepository(initialCart: testCart)
        ..checkoutGate = checkoutGate.future
        ..checkoutError = const CommerceFailure(
          message: 'Please retry checkout.',
          statusCode: 500,
        );
      await _pumpPage(
        tester,
        const CheckoutPage(),
        repository,
        initialCart: testCart,
      );
      await _enterDeliveryDetails(tester);
      FocusManager.instance.primaryFocus?.unfocus();
      await tester.pumpAndSettle();
      await tester.drag(find.byType(ListView), const Offset(0, -350));
      await tester.pumpAndSettle();
      final submitOrder = find.textContaining('Submit Order');
      await tester.ensureVisible(submitOrder);
      await tester.tap(submitOrder);
      await tester.pump();

      expect(repository.checkoutCalls, 1);
      expect(
        tester.widget<FilledButton>(find.byType(FilledButton)).onPressed,
        isNull,
      );

      checkoutGate.complete();
      await tester.pumpAndSettle();
      expect(repository.checkoutCalls, 1);
      expect(find.text('Please retry checkout.'), findsOneWidget);
    },
  );

  testWidgets('Checkout shows an empty-cart state when server cart is empty', (
    tester,
  ) async {
    await _pumpPage(tester, const CheckoutPage(), FakeEcommerceRepository());
    expect(find.text('Your cart is empty'), findsOneWidget);
    expect(find.text('Add available items before checkout.'), findsOneWidget);
  });

  testWidgets('Order and payment confirmations survive navigation', (
    tester,
  ) async {
    final repository = FakeEcommerceRepository(initialCart: testCart);
    final router = GoRouter(
      routes: [
        GoRoute(path: '/', builder: (_, _) => const CheckoutPage()),
        GoRoute(
          path: '/payment/:orderId',
          builder: (_, state) =>
              PaymentPage(orderId: int.parse(state.pathParameters['orderId']!)),
        ),
        GoRoute(
          path: '/shop',
          builder: (_, _) => const Scaffold(body: Text('Shop destination')),
        ),
      ],
    );
    addTearDown(router.dispose);
    await _pumpPage(
      tester,
      const CheckoutPage(),
      repository,
      router: router,
      slipPicker: FakePaymentSlipPicker(
        SelectedPaymentSlip(
          bytes: base64Decode(
            'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR4nGNgYGD4DwABBAEAX+XDSwAAAABJRU5ErkJggg==',
          ),
          fileName: 'payment.png',
        ),
      ),
    );
    await _enterDeliveryDetails(tester);
    FocusManager.instance.primaryFocus?.unfocus();
    await tester.pumpAndSettle();
    final submitOrder = find.textContaining('Submit Order');
    await tester.ensureVisible(submitOrder);
    await tester.tap(submitOrder);
    await tester.pumpAndSettle();
    expect(find.byType(PaymentPage), findsOneWidget);
    expect(
      find.text('Order placed. Submit your payment slip to continue.'),
      findsOneWidget,
    );

    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Choose Slip Image (JPG, PNG, up to 5 MB)'));
    await tester.pumpAndSettle();
    final submitPayment = find.widgetWithText(
      FilledButton,
      'Submit Payment Slip',
    );
    await tester.drag(
      find.descendant(
        of: find.byType(PaymentPage),
        matching: find.byType(ListView),
      ),
      const Offset(0, -500),
    );
    await tester.pumpAndSettle();
    await tester.ensureVisible(submitPayment);
    await tester.tap(submitPayment);
    await tester.pumpAndSettle();
    expect(find.text('Shop destination'), findsOneWidget);
    expect(
      find.text('Your payment is submitted and pending review.'),
      findsOneWidget,
    );
  });

  testWidgets('KPay shows unavailable methods and submitted review states', (
    tester,
  ) async {
    final repository = FakeEcommerceRepository();
    await _pumpPage(
      tester,
      const PaymentPage(orderId: 13),
      repository,
      order: testOrder,
      paymentMethods: const [],
    );
    expect(find.text('No payment methods'), findsOneWidget);

    final submittedOrder = _withStatus(testOrder, 'payment_submitted');
    await _pumpPage(
      tester,
      const PaymentPage(orderId: 13),
      repository,
      order: submittedOrder,
    );
    await tester.drag(find.byType(ListView), const Offset(0, -500));
    await tester.pumpAndSettle();
    expect(
      find.text('Your payment is submitted and pending review.'),
      findsOneWidget,
    );
    expect(
      tester
          .widget<FilledButton>(
            find.widgetWithText(FilledButton, 'Submit Payment Slip'),
          )
          .onPressed,
      isNull,
    );
  });

  testWidgets('KPay rejects unsupported image extensions before submission', (
    tester,
  ) async {
    final repository = FakeEcommerceRepository();
    await _pumpPage(
      tester,
      const PaymentPage(orderId: 13),
      repository,
      slipPicker: FakePaymentSlipPicker(
        SelectedPaymentSlip(
          bytes: Uint8List.fromList([1, 2, 3]),
          fileName: 'payment.pdf',
        ),
      ),
    );

    await tester.tap(find.text('Choose Slip Image (JPG, PNG, up to 5 MB)'));
    await tester.pumpAndSettle();
    expect(find.text('Choose a JPG or PNG image.'), findsOneWidget);
    expect(repository.paymentSubmissionCalls, 0);
  });

  testWidgets('KPay upload failures remain visible and allow retry', (
    tester,
  ) async {
    final repository = FakeEcommerceRepository()
      ..paymentError = const CommerceFailure(
        message: 'Payment upload failed. Try again.',
        statusCode: 500,
      );
    await _pumpPage(
      tester,
      const PaymentPage(orderId: 13),
      repository,
      slipPicker: FakePaymentSlipPicker(
        SelectedPaymentSlip(
          bytes: Uint8List.fromList(
            base64Decode(
              'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR4nGNgYGD4DwABBAEAX+XDSwAAAABJRU5ErkJggg==',
            ),
          ),
          fileName: 'payment.png',
        ),
      ),
    );

    await tester.tap(find.text('Choose Slip Image (JPG, PNG, up to 5 MB)'));
    await tester.pumpAndSettle();
    final submitPayment = find.widgetWithText(
      FilledButton,
      'Submit Payment Slip',
    );
    await tester.drag(find.byType(ListView), const Offset(0, -500));
    await tester.pumpAndSettle();
    await tester.ensureVisible(submitPayment);
    await tester.tap(submitPayment);
    await tester.pumpAndSettle();

    expect(repository.paymentSubmissionCalls, 1);
    expect(find.text('Payment upload failed. Try again.'), findsOneWidget);
  });

  testWidgets('a timed out payment stops loading and asks to check Orders', (
    tester,
  ) async {
    final repository = _PendingPaymentRepository();
    await _pumpPage(
      tester,
      const PaymentPage(orderId: 13),
      repository,
      slipPicker: FakePaymentSlipPicker(
        SelectedPaymentSlip(
          bytes: base64Decode(
            'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR4nGNgYGD4DwABBAEAX+XDSwAAAABJRU5ErkJggg==',
          ),
          fileName: 'payment.png',
        ),
      ),
    );
    await tester.tap(find.text('Choose Slip Image (JPG, PNG, up to 5 MB)'));
    await tester.pumpAndSettle();
    final submit = find.widgetWithText(FilledButton, 'Submit Payment Slip');
    await tester.drag(find.byType(ListView), const Offset(0, -500));
    await tester.pumpAndSettle();
    await tester.ensureVisible(submit);
    await tester.pumpAndSettle();
    await tester.tap(submit);
    await tester.pump();
    await tester.pump(const Duration(seconds: 10));
    await tester.pumpAndSettle();
    expect(repository.paymentSubmissionCalls, 1);
    expect(
      find.text(TranslationRuntime.messages.checkOrdersBeforeSubmittingAgain),
      findsOneWidget,
    );
    expect(tester.widget<FilledButton>(submit).onPressed, isNull);
  });

  testWidgets('KPay rejects files larger than the upload limit', (
    tester,
  ) async {
    await _pumpPage(
      tester,
      const PaymentPage(orderId: 13),
      FakeEcommerceRepository(),
      slipPicker: FakePaymentSlipPicker(
        SelectedPaymentSlip(
          bytes: Uint8List(5120 * 1024 + 1),
          fileName: 'payment.jpg',
        ),
      ),
    );

    await tester.tap(find.text('Choose Slip Image (JPG, PNG, up to 5 MB)'));
    await tester.pumpAndSettle();

    expect(find.text('The image must be smaller than 5 MB.'), findsOneWidget);
    expect(find.text('payment.jpg'), findsNothing);
  });

  testWidgets('Orders show server status and confirm eligible cancellation', (
    tester,
  ) async {
    final repository = FakeEcommerceRepository(initialCart: const Cart.empty());
    await _pumpPage(tester, const OrdersPage(), repository);

    expect(find.text('Ordered'), findsOneWidget);
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Cancel Order'));
    await tester.pumpAndSettle();

    expect(repository.cancelCalls, 1);
    expect(find.text('Order cancelled.'), findsOneWidget);
  });

  testWidgets('Orders present an empty state with a shop action', (
    tester,
  ) async {
    final repository = FakeEcommerceRepository.emptyOrders();
    await _pumpPage(tester, const OrdersPage(), repository);

    expect(find.text('No orders yet'), findsOneWidget);
    expect(find.text('Browse Shop'), findsOneWidget);
  });

  testWidgets('Orders load additional server pages and status labels', (
    tester,
  ) async {
    final repository = FakeEcommerceRepository.withSecondPage(
      nextOrder: _withStatus(testOrder, 'payment_submitted'),
    );
    await _pumpPage(tester, const OrdersPage(), repository);

    expect(find.text('Load More'), findsOneWidget);
    await tester.tap(find.text('Load More'));
    await tester.pumpAndSettle();

    expect(find.text('Payment Submitted'), findsOneWidget);
    expect(find.text('Load More'), findsNothing);
  });

  testWidgets('Order Detail shows snapshots and payment rejection reason', (
    tester,
  ) async {
    final rejectedOrder = _withStatus(
      testOrder,
      'payment_rejected',
      rejectionReason: 'The uploaded image is unclear.',
    );
    await _pumpPage(
      tester,
      const OrderDetailPage(orderId: 13),
      FakeEcommerceRepository(initialOrder: rejectedOrder),
      order: rejectedOrder,
    );

    await tester.drag(find.byType(ListView), const Offset(0, -500));
    await tester.pumpAndSettle();
    expect(find.textContaining('DSF-ORDER-0013'), findsOneWidget);
    expect(find.text('Aung Aung'), findsOneWidget);
    expect(
      find.textContaining('The uploaded image is unclear.'),
      findsOneWidget,
    );
    expect(find.text('Resubmit Payment Slip'), findsOneWidget);
  });

  testWidgets('Order Detail exposes safe payment-slip access errors', (
    tester,
  ) async {
    final orderWithSlip = ShopOrder(
      id: testOrder.id,
      orderNumber: testOrder.orderNumber,
      deliveryName: testOrder.deliveryName,
      phone: testOrder.phone,
      address: testOrder.address,
      township: testOrder.township,
      subtotal: testOrder.subtotal,
      totalAmount: testOrder.totalAmount,
      status: testOrder.status,
      rejectionReason: testOrder.rejectionReason,
      createdAt: testOrder.createdAt,
      items: testOrder.items,
      payments: [
        OrderPayment(
          id: 21,
          amount: testOrder.totalAmount,
          status: 'pending',
          rejectionReason: null,
          slipUrl: 'https://example.test/slips/payment.png',
        ),
      ],
    );
    final repository = FakeEcommerceRepository(initialOrder: orderWithSlip)
      ..slipError = const CommerceFailure(
        message: 'Payment slip is unavailable.',
        statusCode: 403,
      );
    await _pumpPage(
      tester,
      const OrderDetailPage(orderId: 13),
      repository,
      order: orderWithSlip,
    );

    await tester.drag(find.byType(ListView), const Offset(0, -800));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('View Payment Slip'));
    await tester.tap(find.text('View Payment Slip'));
    await tester.pumpAndSettle();
    expect(find.text('Payment slip is unavailable.'), findsOneWidget);
  });

  testWidgets('all ecommerce screens fit approved phone widths', (
    tester,
  ) async {
    addTearDown(() => resetResponsiveTestViewport(tester));
    final pages = <Widget>[
      const ShopPage(),
      const ItemDetailPage(itemId: 8),
      const CartPage(),
      const CheckoutPage(),
      const PaymentPage(orderId: 13),
      const OrdersPage(),
      const OrderDetailPage(orderId: 13),
    ];

    for (final viewport in responsivePhoneViewports()) {
      for (final page in pages) {
        await _pumpPage(
          tester,
          page,
          FakeEcommerceRepository(initialCart: testCart),
          initialCart: testCart,
          viewport: viewport,
        );
        final exception = tester.takeException();
        expect(
          exception,
          isNull,
          reason: '${page.runtimeType} at $viewport: $exception',
        );
      }
    }
  });

  testWidgets(
    'Checkout keeps delivery fields and submit reachable with keyboard',
    (tester) async {
      addTearDown(() => resetResponsiveTestViewport(tester));
      const viewport = Size(320, 640);
      await _pumpPage(
        tester,
        const CheckoutPage(),
        FakeEcommerceRepository(initialCart: testCart),
        initialCart: testCart,
        viewport: viewport,
        mediaQueryData: responsiveMediaQueryData(
          viewport,
        ).copyWith(viewInsets: const EdgeInsets.only(bottom: 260)),
      );

      await _enterDeliveryDetails(tester);
      FocusManager.instance.primaryFocus?.unfocus();
      await tester.pumpAndSettle();
      final submitOrder = find.byType(FilledButton, skipOffstage: false);
      await tester.ensureVisible(submitOrder);
      await tester.pumpAndSettle();

      expect(
        tester.getRect(submitOrder).bottom,
        lessThanOrEqualTo(viewport.height - 260),
      );
      expect(tester.takeException(), isNull);
    },
  );
}

Future<void> _pumpPage(
  WidgetTester tester,
  Widget page,
  FakeEcommerceRepository repository, {
  Cart? initialCart,
  List<ShopItem>? shopItems,
  List<ShopCategory>? shopCategories,
  Object? shopItemsError,
  ShopItem? shopItem,
  ShopOrder? order,
  List<PaymentMethod>? paymentMethods,
  PaymentSlipPicker? slipPicker,
  Size? viewport,
  MediaQueryData? mediaQueryData,
  CartStateController Function()? cartController,
  GoRouter? router,
}) async {
  if (viewport != null) {
    setResponsiveTestViewport(tester, viewport);
  }
  await tester.pumpWidget(
    ProviderScope(
      key: UniqueKey(),
      overrides: [
        authStateProvider.overrideWith(_AuthenticatedAuthStateController.new),
        ecommerceRepositoryProvider.overrideWithValue(repository),
        cartStateProvider.overrideWith(
          cartController ??
              () => TestCartStateController(initialCart ?? repository.cart),
        ),
        shopItemsProvider.overrideWith((ref) async {
          if (shopItemsError case final error?) {
            throw error;
          }
          return shopItems ?? repository.items;
        }),
        if (shopCategories != null)
          shopCategoriesProvider.overrideWith((ref) async => shopCategories),
        shopItemProvider.overrideWith(
          (ref, itemId) async => shopItem ?? repository.items.first,
        ),
        shopOrderProvider.overrideWith(
          (ref, orderId) async => order ?? repository.order,
        ),
        paymentMethodsProvider.overrideWith(
          (ref) async => paymentMethods ?? repository.methods,
        ),
        ordersPageProvider.overrideWith(
          (ref, pageNumber) async => repository.ordersPage,
        ),
        paymentSlipPickerProvider.overrideWithValue(
          slipPicker ?? FakePaymentSlipPicker(null),
        ),
      ],
      child: router != null
          ? MaterialApp.router(routerConfig: router)
          : MaterialApp(
              home: mediaQueryData != null || viewport != null
                  ? MediaQuery(
                      data:
                          mediaQueryData ?? responsiveMediaQueryData(viewport!),
                      child: page,
                    )
                  : page,
            ),
    ),
  );
  await tester.pumpAndSettle();
}

class _AuthenticatedAuthStateController extends AuthStateController {
  @override
  Future<AuthUser?> build() async =>
      const AuthUser(id: 1, name: 'Test User', email: 'test@example.com');
}

class _PendingPaymentRepository extends FakeEcommerceRepository {
  @override
  Future<ShopOrder> submitPayment({
    required int orderId,
    required int paymentMethodId,
    required int amount,
    required Uint8List slipBytes,
    required String fileName,
  }) {
    paymentSubmissionCalls++;
    return Completer<ShopOrder>().future;
  }
}

Future<void> _enterDeliveryDetails(WidgetTester tester) async {
  for (final entry in {
    'delivery_name': 'Aung Aung',
    'phone': '09123456789',
    'township': 'Sanchaung',
    'address': '12 Main Street',
  }.entries) {
    await tester.enterText(
      find.byKey(ValueKey('checkout-${entry.key}')),
      entry.value,
    );
  }
}

ShopOrder _withStatus(
  ShopOrder order,
  String status, {
  String? rejectionReason,
}) => ShopOrder(
  id: order.id,
  orderNumber: order.orderNumber,
  deliveryName: order.deliveryName,
  phone: order.phone,
  address: order.address,
  township: order.township,
  subtotal: order.subtotal,
  totalAmount: order.totalAmount,
  status: status,
  rejectionReason: rejectionReason,
  createdAt: order.createdAt,
  items: order.items,
  payments: order.payments,
);

class _PendingCartController extends CartStateController {
  _PendingCartController(this.cartFuture);

  final Future<Cart> cartFuture;

  @override
  Future<Cart> build() => cartFuture;
}

class _FailedCartController extends CartStateController {
  @override
  Future<Cart> build() => Future.error(
    const CommerceFailure(message: 'Cart service is unavailable.'),
  );
}
