import "package:amana/core/utils/item_filters.dart";
import "package:amana/features/home/presentation/screens/item_details_screen.dart";
import "package:amana/features/reporting/presentation/screens/report_item.dart";
import "package:flutter/material.dart";
import "package:flutter_test/flutter_test.dart";

void main() {
  group("item filters", () {
    final wallet = {
      "title": "Leather wallet",
      "category": "Accessories",
      "location": "Main library",
      "description": "A brown leather wallet",
    };

    test("All category includes every item", () {
      expect(itemMatchesCategory(wallet, "All"), isTrue);
    });

    test("category filtering handles plural category labels", () {
      expect(itemMatchesCategory(wallet, "Accessories"), isTrue);
      expect(
        itemMatchesCategory({"category": "Clothing"}, "Clothings"),
        isTrue,
      );
      expect(itemMatchesCategory(wallet, "Electronics"), isFalse);
    });

    test("search matches item fields without case sensitivity", () {
      expect(itemMatchesSearch(wallet, "MAIN LIBRARY"), isTrue);
      expect(itemMatchesSearch(wallet, "brown leather"), isTrue);
      expect(itemMatchesSearch(wallet, "backpack"), isFalse);
      expect(itemMatchesSearch(wallet, "  "), isTrue);
    });
  });

  testWidgets("edit report form loads saved item values", (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: ReportItem(
          item: {
            "id": "item-1",
            "title": "Navy backpack",
            "type": "found",
            "category": "Bags",
            "description": "Small notebook inside",
            "location": "Library",
            "date": DateTime(2025, 2, 12),
          },
        ),
      ),
    );

    expect(find.text("Edit report"), findsOneWidget);
    expect(find.text("Save changes"), findsOneWidget);
    final titleField = tester.widget<TextField>(find.byType(TextField).first);
    expect(titleField.controller?.text, "Navy backpack");
  });

  testWidgets("report photo picker offers camera and gallery", (tester) async {
    await tester.pumpWidget(MaterialApp(home: ReportItem()));
    await tester.tap(find.text("Add a photo"));
    await tester.pumpAndSettle();

    expect(find.text("Take a photo"), findsOneWidget);
    expect(find.text("Choose from gallery"), findsOneWidget);
  });

  testWidgets("found item details offer the owner claims view", (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: ItemDetailsScreen(
          item: {
            "id": "found-item-1",
            "type": "found",
            "title": "Brown wallet",
            "description": "Leather wallet",
            "location": "Library",
          },
        ),
      ),
    );

    expect(find.text("Owner view"), findsOneWidget);
  });

  testWidgets("empty claim submission shows what is required", (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: ItemDetailsScreen(
          item: {
            "id": "found-item-1",
            "type": "found",
            "title": "Brown wallet",
            "description": "Leather wallet",
            "location": "Library",
          },
        ),
      ),
    );

    await tester.ensureVisible(find.text("This might be mine"));
    await tester.pumpAndSettle();
    await tester.tap(find.text("This might be mine"));
    await tester.pumpAndSettle();
    await tester.tap(find.text("Send claim"));
    await tester.pump();

    expect(
      find.text("Please share one detail so the finder can verify your claim."),
      findsOneWidget,
    );
  });
}
