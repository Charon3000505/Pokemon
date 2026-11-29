import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_apps/data/pokemon_data.dart';
import 'package:flutter_apps/pages/detail_page.dart';
import 'package:flutter_apps/pages/home_page.dart';
import 'package:flutter_apps/pages/pokedex_page.dart';
import 'package:flutter_apps/main.dart';

void main() {
  testWidgets('Pokemon home page loads', (WidgetTester tester) async {
    await tester.pumpWidget(const MyApp());

    expect(find.text('PokeDex'), findsOneWidget);
    expect(find.text('Search Pokemon'), findsOneWidget);
  });

  testWidgets('Pokemon detail shows Pokédex entry data', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: DetailPage(
          pokemon: dataPokemon.first,
          type: dataPokemon.first.type,
          isFavorite: false,
        ),
      ),
    );
    await tester.pump();

    expect(find.text('#001'), findsWidgets);
    expect(find.text('Seed Pokémon'), findsWidgets);
    expect(find.text('Base Stats'), findsOneWidget);
    expect(find.text('Weaknesses'), findsOneWidget);
    expect(find.text('Evolution Line'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('pages fit phone, tablet, and desktop widths', (
    WidgetTester tester,
  ) async {
    const sizes = [
      Size(320, 568),
      Size(360, 760),
      Size(768, 1024),
      Size(1024, 768),
      Size(1440, 900),
    ];

    for (final size in sizes) {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;

      await tester.pumpWidget(const MaterialApp(home: HomePage()));
      await tester.pump();
      expect(tester.takeException(), isNull, reason: 'Home at $size');

      await tester.pumpWidget(const MaterialApp(home: PokedexPage()));
      await tester.pump();
      expect(tester.takeException(), isNull, reason: 'Pokedex at $size');

      await tester.pumpWidget(
        MaterialApp(
          home: DetailPage(
            pokemon: dataPokemon.first,
            type: dataPokemon.first.type,
            isFavorite: false,
          ),
        ),
      );
      await tester.pump();
      expect(tester.takeException(), isNull, reason: 'Detail at $size');
    }

    tester.view.resetPhysicalSize();
    tester.view.resetDevicePixelRatio();
  });
}
