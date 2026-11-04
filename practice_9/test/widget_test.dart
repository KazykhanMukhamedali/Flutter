import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'package:shop/books_screen.dart';
import 'package:shop/cart_screen.dart';
import 'package:shop/models/cart.dart';

Widget wrap(Widget child) {
  return ChangeNotifierProvider(
    create: (_) => Cart(),
    child: MaterialApp(
      routes: {
        '/': (_) => child,
        '/cart': (_) => const CartScreen(),
      },
    ),
  );
}

void main() {
  testWidgets('Books screen shows titles and prices', (tester) async {
    await tester.pumpWidget(wrap(const BooksScreen()));

    expect(find.text('Books'), findsOneWidget);
    expect(find.text('Widgets All the Way Down'), findsOneWidget);
    expect(find.textContaining('4200 ₸'), findsOneWidget);
  });

  testWidgets('Add shows SnackBar and marks row Added', (tester) async {
    await tester.pumpWidget(wrap(const BooksScreen()));

    await tester.tap(find.widgetWithText(OutlinedButton, 'Add').first);
    await tester.pump();

    expect(find.byType(SnackBar), findsOneWidget);
    expect(find.text('Added'), findsWidgets);
  });

  testWidgets('Cart model counts distinct books after two Add taps',
          (tester) async {
        final cart = Cart();
        await tester.pumpWidget(
          ChangeNotifierProvider<Cart>.value(
            value: cart,
            child: const MaterialApp(home: BooksScreen()),
          ),
        );

        // No books yet
        expect(cart.count, 0);

        // Add first book
        await tester.tap(find.widgetWithText(OutlinedButton, 'Add').first);
        await tester.pump();
        expect(cart.count, 1);

        // Add second book (the first 'Add' button is now gone for book #1,
        // so .first points to book #2)
        await tester.tap(find.widgetWithText(OutlinedButton, 'Add').first);
        await tester.pump();
        expect(cart.count, 2);

        // Badge text is rendered somewhere in the tree
        expect(find.text('2'), findsWidgets);
      });
}