import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_apps/data/pokemon_data.dart';
import 'package:flutter_apps/models/pokemon.dart';
import 'package:flutter_apps/pages/detail_page.dart';
import 'package:flutter_apps/widgets/pokemon_card.dart';
import 'package:flutter_apps/widgets/pokemon_list.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final List<Pokemon> pokemon = dataPokemon;
  final TextEditingController _searchController = TextEditingController();
  final Set<String> _favoritePokemon = {};

  String _searchQuery = '';
  bool _showFavoriteOnly = false;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _toggleFavorite(String name) {
    setState(() {
      if (_favoritePokemon.contains(name)) {
        _favoritePokemon.remove(name);
      } else {
        _favoritePokemon.add(name);
      }
    });
  }

  Future<void> _openDetail(Pokemon pokemon, bool isFavorite) async {
    final result = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => DetailPage(
          pokemon: pokemon,
          type: pokemon.type,
          isFavorite: isFavorite,
        ),
      ),
    );

    if (result != null) {
      setState(() {
        if (result) {
          _favoritePokemon.add(pokemon.name);
        } else {
          _favoritePokemon.remove(pokemon.name);
        }
      });
    }
  }

  List<Pokemon> get _filteredPokemon {
    final query = _searchQuery.toLowerCase();
    return pokemon.where((item) {
      final matchesSearch = item.name.toLowerCase().contains(query);
      final matchesFavorite =
          !_showFavoriteOnly || _favoritePokemon.contains(item.name);
      return matchesSearch && matchesFavorite;
    }).toList();
  }

  Future<void> _surpriseMe(List<Pokemon> candidates) async {
    if (candidates.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Plot twist: tidak ada Pokemon yang cocok!'),
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    final randomItem = candidates[Random().nextInt(candidates.length)];
    await _openDetail(randomItem, _favoritePokemon.contains(randomItem.name));
  }

  @override
  Widget build(BuildContext context) {
    final filtered = _filteredPokemon;

    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FB),
      appBar: AppBar(
        elevation: 0,
        scrolledUnderElevation: 0,
        backgroundColor: const Color(0xFFF5F7FB),
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(
                  colors: [Color(0xFFEF5350), Color(0xFFEF5350), Colors.white],
                  stops: [0, 0.48, 0.52],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ),
                border: Border.fromBorderSide(
                  BorderSide(color: Color(0xFF20283A), width: 2),
                ),
              ),
            ),
            const SizedBox(width: 10),
            const Text(
              'PokeDex',
              style: TextStyle(
                color: Color(0xFF20283A),
                fontWeight: FontWeight.w900,
                letterSpacing: -0.5,
              ),
            ),
          ],
        ),
        centerTitle: true,
        actions: [
          IconButton(
            tooltip: 'Surprise me',
            onPressed: () => _surpriseMe(filtered),
            icon: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: const Color(0xFFFFC928),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(
                Icons.auto_awesome,
                color: Color(0xFF20283A),
                size: 20,
              ),
            ),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: SafeArea(
        top: false,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 10),
              child: Column(
                children: [
                  TextField(
                    controller: _searchController,
                    onChanged: (value) => setState(() => _searchQuery = value),
                    decoration: InputDecoration(
                      hintText: 'Search Pokemon',
                      prefixIcon: const Icon(Icons.search_rounded),
                      suffixIcon: _searchQuery.isEmpty
                          ? null
                          : IconButton(
                              tooltip: 'Clear',
                              onPressed: () {
                                _searchController.clear();
                                setState(() => _searchQuery = '');
                              },
                              icon: const Icon(Icons.close_rounded),
                            ),
                      filled: true,
                      fillColor: Colors.white,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(18),
                        borderSide: BorderSide.none,
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(18),
                        borderSide: BorderSide(
                          color: Colors.blueGrey.withValues(alpha: 0.12),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Text(
                        '${filtered.length} Pokemon',
                        style: const TextStyle(
                          color: Color(0xFF69758A),
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const Spacer(),
                      FilterChip(
                        selected: _showFavoriteOnly,
                        avatar: Icon(
                          _showFavoriteOnly
                              ? Icons.favorite
                              : Icons.favorite_border,
                          size: 18,
                          color: _showFavoriteOnly
                              ? Colors.white
                              : const Color(0xFF69758A),
                        ),
                        label: const Text('Favorites'),
                        labelStyle: TextStyle(
                          color: _showFavoriteOnly
                              ? Colors.white
                              : const Color(0xFF69758A),
                          fontWeight: FontWeight.w800,
                        ),
                        selectedColor: const Color(0xFFEF5350),
                        backgroundColor: Colors.white,
                        side: BorderSide.none,
                        showCheckmark: false,
                        onSelected: (value) {
                          setState(() => _showFavoriteOnly = value);
                        },
                      ),
                    ],
                  ),
                ],
              ),
            ),
            Expanded(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  if (filtered.isEmpty) {
                    return Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.search_off_rounded,
                            size: 64,
                            color: Colors.blueGrey.withValues(alpha: 0.35),
                          ),
                          const SizedBox(height: 12),
                          const Text(
                            'No Pokemon found',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ],
                      ),
                    );
                  }

                  if (constraints.maxWidth <= 425) {
                    return ListView.builder(
                      padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                      itemCount: filtered.length,
                      itemBuilder: (context, index) {
                        final item = filtered[index];
                        final isFavorite = _favoritePokemon.contains(item.name);
                        return PokemonList(
                          pokemon: item,
                          isFavorite: isFavorite,
                          onTap: () => _openDetail(item, isFavorite),
                          onFavoriteTap: () => _toggleFavorite(item.name),
                          type: item.type,
                        );
                      },
                    );
                  }

                  int column = 2;
                  if (constraints.maxWidth >= 1024) {
                    column = 4;
                  } else if (constraints.maxWidth > 768) {
                    column = 3;
                  }

                  return GridView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: column,
                      crossAxisSpacing: 14,
                      mainAxisSpacing: 14,
                      childAspectRatio: 0.82,
                    ),
                    itemCount: filtered.length,
                    itemBuilder: (context, index) {
                      final item = filtered[index];
                      final isFavorite = _favoritePokemon.contains(item.name);
                      return PokemonCard(
                        pokemon: item,
                        type: item.type,
                        isFavorite: isFavorite,
                        onTap: () => _openDetail(item, isFavorite),
                        onFavoriteTap: () => _toggleFavorite(item.name),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
