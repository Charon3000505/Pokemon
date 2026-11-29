import 'package:flutter/material.dart';
import 'package:flutter_apps/data/pokemon_data.dart';
import 'package:flutter_apps/models/pokemon.dart';

class DetailPage extends StatefulWidget {
  final Pokemon pokemon;
  final String type;
  final bool isFavorite;

  const DetailPage({
    super.key,
    required this.pokemon,
    required this.type,
    required this.isFavorite,
  });

  @override
  State<DetailPage> createState() => _DetailPageState();
}

class _DetailPageState extends State<DetailPage> {
  late bool _isFavorite;
  bool _isShiny = false;
  int _movieIndex = 0;

  @override
  void initState() {
    super.initState();
    _isFavorite = widget.isFavorite;
  }

  Color get _typeColor {
    final type = widget.type;
    if (type.contains('Water')) return const Color(0xFF2196F3);
    if (type.contains('Poison')) return const Color(0xFF9C27B0);
    if (type.contains('Grass')) return const Color(0xFF4CAF50);
    if (type.contains('Electric')) return const Color(0xFFFFC107);
    if (type.contains('Dragon')) return const Color(0xFF3F51B5);
    if (type.contains('Fire')) return const Color(0xFFEF5350);
    if (type.contains('Ice')) return const Color(0xFF26A69A);
    if (type.contains('Fighting')) return const Color(0xFFFB8C00);
    return const Color(0xFF9E9E9E);
  }

  void _back() => Navigator.pop(context, _isFavorite);

  String get _entryNumber {
    final index = dataPokemon.indexWhere(
      (pokemon) => pokemon.name == widget.pokemon.name,
    );
    return '#${(index + 1).toString().padLeft(3, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    final pokemon = widget.pokemon;
    final screenWidth = MediaQuery.sizeOf(context).width;
    final expandedHeight = screenWidth >= 1200
        ? (screenWidth * 0.28).clamp(460.0, 580.0)
        : screenWidth >= 760
        ? 400.0
        : 340.0;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) _back();
      },
      child: Scaffold(
        backgroundColor: const Color(0xFFF2F4F8),
        body: CustomScrollView(
          slivers: [
            SliverAppBar(
              expandedHeight: expandedHeight,
              pinned: true,
              backgroundColor: const Color(0xFFE53935),
              foregroundColor: Colors.white,
              title: Text(
                pokemon.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontWeight: FontWeight.w900),
              ),
              titleSpacing: 0,
              leading: IconButton(
                onPressed: _back,
                icon: const Icon(Icons.arrow_back_rounded),
              ),
              actions: [
                IconButton(
                  tooltip: _isShiny ? 'Normal mode' : 'Shiny mode',
                  onPressed: () => setState(() => _isShiny = !_isShiny),
                  icon: Icon(
                    _isShiny ? Icons.auto_awesome : Icons.auto_awesome_outlined,
                    color: _isShiny ? const Color(0xFFFFD54F) : Colors.white,
                  ),
                ),
                IconButton(
                  onPressed: () => setState(() => _isFavorite = !_isFavorite),
                  icon: Icon(
                    _isFavorite ? Icons.favorite : Icons.favorite_border,
                    color: _isFavorite ? const Color(0xFFFFCDD2) : Colors.white,
                  ),
                ),
                const SizedBox(width: 8),
              ],
              flexibleSpace: FlexibleSpaceBar(
                background: _PokedexHero(
                  pokemon: pokemon,
                  isShiny: _isShiny,
                  typeColor: _typeColor,
                  entryNumber: _entryNumber,
                ),
              ),
              bottom: PreferredSize(
                preferredSize: const Size.fromHeight(7),
                child: Container(
                  height: 7,
                  decoration: const BoxDecoration(
                    color: Color(0xFF20232B),
                    boxShadow: [
                      BoxShadow(
                        color: Color(0x44000000),
                        blurRadius: 5,
                        offset: Offset(0, 3),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 1440),
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 20, 16, 32),
                    child: LayoutBuilder(
                      builder: (context, constraints) {
                        final info = _DetailInfo(
                          pokemon: pokemon,
                          typeColor: _typeColor,
                          entryNumber: _entryNumber,
                        );
                        final media = _DetailMedia(
                          pokemon: pokemon,
                          movieIndex: _movieIndex,
                          onMovieChanged: (index) =>
                              setState(() => _movieIndex = index),
                        );
                        if (constraints.maxWidth > 800) {
                          return Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(flex: 11, child: info),
                              const SizedBox(width: 20),
                              Expanded(flex: 9, child: media),
                            ],
                          );
                        }
                        return Column(
                          children: [info, const SizedBox(height: 18), media],
                        );
                      },
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PokedexHero extends StatelessWidget {
  final Pokemon pokemon;
  final bool isShiny;
  final Color typeColor;
  final String entryNumber;

  const _PokedexHero({
    required this.pokemon,
    required this.isShiny,
    required this.typeColor,
    required this.entryNumber,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        const DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFFFF514B), Color(0xFFD9272E)],
            ),
          ),
        ),
        Positioned(
          right: -56,
          top: 46,
          child: Container(
            width: 190,
            height: 190,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white12, width: 24),
            ),
          ),
        ),
        Positioned(
          left: 18,
          top: 78,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'POKÉDEX ENTRY',
                style: TextStyle(
                  color: Colors.white70,
                  fontSize: 11,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 1.8,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                entryNumber,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 22,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 1,
                ),
              ),
            ],
          ),
        ),
        Positioned(
          left: 16,
          right: 16,
          top: 126,
          bottom: 24,
          child: Container(
            decoration: BoxDecoration(
              color: const Color(0xFF20232B),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: const Color(0xFF111318), width: 4),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x44000000),
                  blurRadius: 10,
                  offset: Offset(0, 5),
                ),
              ],
            ),
            child: Container(
              margin: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: const Color(0xFFF2F4F8),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: Colors.white, width: 2),
              ),
              child: Stack(
                children: [
                  Positioned(
                    left: 12,
                    top: 12,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: typeColor.withValues(alpha: 0.13),
                        borderRadius: BorderRadius.circular(99),
                      ),
                      child: Text(
                        pokemon.category,
                        style: TextStyle(
                          color: typeColor,
                          fontSize: 10,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ),
                  ),
                  Positioned.fill(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(28, 26, 28, 8),
                      child: Hero(
                        tag: pokemon.name,
                        child: ColorFiltered(
                          colorFilter: isShiny
                              ? const ColorFilter.mode(
                                  Color(0x66FFD54F),
                                  BlendMode.screen,
                                )
                              : const ColorFilter.mode(
                                  Colors.transparent,
                                  BlendMode.srcOver,
                                ),
                          child: Image.asset(
                            pokemon.image,
                            fit: BoxFit.contain,
                          ),
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    right: 12,
                    bottom: 10,
                    child: Icon(
                      Icons.circle,
                      size: 12,
                      color: typeColor.withValues(alpha: 0.65),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _DetailInfo extends StatelessWidget {
  final Pokemon pokemon;
  final Color typeColor;
  final String entryNumber;

  const _DetailInfo({
    required this.pokemon,
    required this.typeColor,
    required this.entryNumber,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: typeColor.withValues(alpha: 0.12),
            blurRadius: 24,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(
                  pokemon.name,
                  style: const TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.w900,
                    color: Color(0xFF20283A),
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFF20283A),
                  borderRadius: BorderRadius.circular(99),
                ),
                child: Text(
                  entryNumber,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w900,
                    fontSize: 12,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            pokemon.category,
            style: TextStyle(
              color: Colors.blueGrey.shade500,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: pokemon.type
                .split('/')
                .map(
                  (type) => Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 7,
                    ),
                    decoration: BoxDecoration(
                      color: typeColor.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(99),
                    ),
                    child: Text(
                      type.trim(),
                      style: TextStyle(
                        color: typeColor,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ),
                )
                .toList(),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _MeasureTile(
                  icon: Icons.height_rounded,
                  label: 'HEIGHT',
                  value: pokemon.height,
                  color: typeColor,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _MeasureTile(
                  icon: Icons.monitor_weight_outlined,
                  label: 'WEIGHT',
                  value: pokemon.weight,
                  color: typeColor,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xFFF4F6FA),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              children: [
                Icon(Icons.bolt_rounded, color: typeColor),
                const SizedBox(width: 8),
                const Text(
                  'ABILITY',
                  style: TextStyle(
                    color: Color(0xFF8490A3),
                    fontSize: 11,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 0.8,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    pokemon.ability,
                    textAlign: TextAlign.end,
                    style: const TextStyle(
                      color: Color(0xFF20283A),
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          const _InfoSectionTitle(title: 'Base Stats'),
          const SizedBox(height: 10),
          ...pokemon.stats.entries.map(
            (stat) =>
                _StatBar(name: stat.key, value: stat.value, color: typeColor),
          ),
          const SizedBox(height: 14),
          const _InfoSectionTitle(title: 'Weaknesses'),
          const SizedBox(height: 8),
          Wrap(
            spacing: 7,
            runSpacing: 7,
            children: pokemon.weaknesses
                .map(
                  (weakness) => Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFEBEE),
                      borderRadius: BorderRadius.circular(99),
                    ),
                    child: Text(
                      weakness,
                      style: const TextStyle(
                        color: Color(0xFFC62828),
                        fontWeight: FontWeight.w800,
                        fontSize: 12,
                      ),
                    ),
                  ),
                )
                .toList(),
          ),
          if (pokemon.evolutions?.isNotEmpty ?? false) ...[
            const SizedBox(height: 20),
            const _InfoSectionTitle(title: 'Evolution Line'),
            const SizedBox(height: 8),
            _EvolutionLine(
              evolutions: pokemon.evolutions!,
              currentPokemon: pokemon.name,
              typeColor: typeColor,
            ),
          ],
          const SizedBox(height: 18),
          Text(
            'Base Power',
            style: TextStyle(
              color: Colors.blueGrey.shade400,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            '${pokemon.basePower}',
            style: const TextStyle(
              fontSize: 30,
              fontWeight: FontWeight.w900,
              color: Color(0xFF20283A),
            ),
          ),
          const Divider(height: 30),
          const Text(
            'Description',
            style: TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w900,
              color: Color(0xFF20283A),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            pokemon.description,
            textAlign: TextAlign.justify,
            style: const TextStyle(height: 1.5),
          ),
          const SizedBox(height: 16),
          const Text(
            'Skills',
            style: TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w900,
              color: Color(0xFF20283A),
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: pokemon.skills
                .map(
                  (skill) => Chip(
                    avatar: const Icon(Icons.star_rounded, size: 18),
                    label: Text(skill),
                    side: BorderSide.none,
                    backgroundColor: typeColor.withValues(alpha: 0.10),
                  ),
                )
                .toList(),
          ),
        ],
      ),
    );
  }
}

class _MeasureTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color color;

  const _MeasureTile({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    color: Color(0xFF8490A3),
                    fontSize: 9,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 0.7,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Color(0xFF20283A),
                    fontWeight: FontWeight.w900,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _InfoSectionTitle extends StatelessWidget {
  final String title;

  const _InfoSectionTitle({required this.title});

  @override
  Widget build(BuildContext context) {
    return Text(
      title,
      style: const TextStyle(
        fontSize: 17,
        fontWeight: FontWeight.w900,
        color: Color(0xFF20283A),
      ),
    );
  }
}

class _StatBar extends StatelessWidget {
  final String name;
  final int value;
  final Color color;

  const _StatBar({
    required this.name,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          SizedBox(
            width: 62,
            child: Text(
              name,
              style: const TextStyle(
                color: Color(0xFF69758A),
                fontSize: 11,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          SizedBox(
            width: 32,
            child: Text(
              '$value',
              textAlign: TextAlign.end,
              style: const TextStyle(
                color: Color(0xFF20283A),
                fontSize: 11,
                fontWeight: FontWeight.w900,
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(99),
              child: LinearProgressIndicator(
                value: (value / 180).clamp(0, 1).toDouble(),
                minHeight: 8,
                color: color,
                backgroundColor: const Color(0xFFE9EDF3),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _EvolutionLine extends StatelessWidget {
  final List<String> evolutions;
  final String currentPokemon;
  final Color typeColor;

  const _EvolutionLine({
    required this.evolutions,
    required this.currentPokemon,
    required this.typeColor,
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          for (var index = 0; index < evolutions.length; index++) ...[
            if (index > 0)
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 6),
                child: Icon(
                  Icons.chevron_right_rounded,
                  color: Color(0xFF9AA4B2),
                ),
              ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
              decoration: BoxDecoration(
                color: evolutions[index] == currentPokemon
                    ? typeColor.withValues(alpha: 0.14)
                    : const Color(0xFFF2F4F8),
                borderRadius: BorderRadius.circular(12),
                border: evolutions[index] == currentPokemon
                    ? Border.all(color: typeColor, width: 1.5)
                    : null,
              ),
              child: Text(
                evolutions[index],
                style: TextStyle(
                  color: const Color(0xFF20283A),
                  fontSize: 11,
                  fontWeight: evolutions[index] == currentPokemon
                      ? FontWeight.w900
                      : FontWeight.w600,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _DetailMedia extends StatefulWidget {
  final Pokemon pokemon;
  final int movieIndex;
  final ValueChanged<int> onMovieChanged;

  const _DetailMedia({
    required this.pokemon,
    required this.movieIndex,
    required this.onMovieChanged,
  });

  @override
  State<_DetailMedia> createState() => _DetailMediaState();
}

class _DetailMediaState extends State<_DetailMedia> {
  late final PageController _pageController;

  @override
  void initState() {
    super.initState();
    _pageController = PageController(
      initialPage: widget.movieIndex,
      viewportFraction: 0.94,
    );
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _goTo(int index) {
    _pageController.animateToPage(
      index,
      duration: const Duration(milliseconds: 320),
      curve: Curves.easeOutCubic,
    );
  }

  @override
  Widget build(BuildContext context) {
    final movies = widget.pokemon.movies;
    if (movies.isEmpty) return const SizedBox.shrink();

    return LayoutBuilder(
      builder: (context, constraints) {
        final compact = constraints.maxWidth < 420;
        final imageHeight = compact ? 190.0 : 260.0;
        return Container(
          padding: EdgeInsets.all(compact ? 12 : 16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(24),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF20283A).withValues(alpha: 0.06),
                blurRadius: 22,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 38,
                    height: 38,
                    decoration: BoxDecoration(
                      color: const Color(0xFFF1F3F8),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(
                      Icons.movie_creation_outlined,
                      color: Color(0xFF596780),
                    ),
                  ),
                  const SizedBox(width: 10),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Pokemon moments',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w900,
                            color: Color(0xFF20283A),
                          ),
                        ),
                        SizedBox(height: 2),
                        Text(
                          'Swipe to explore',
                          style: TextStyle(
                            fontSize: 12,
                            color: Color(0xFF8490A3),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF1F3F8),
                      borderRadius: BorderRadius.circular(99),
                    ),
                    child: Text(
                      '${widget.movieIndex + 1} / ${movies.length}',
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                        color: Color(0xFF596780),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              SizedBox(
                height: imageHeight,
                child: PageView.builder(
                  controller: _pageController,
                  itemCount: movies.length,
                  onPageChanged: widget.onMovieChanged,
                  itemBuilder: (context, index) => Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 5),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(18),
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          Image.network(
                            movies[index],
                            fit: BoxFit.cover,
                            loadingBuilder: (context, child, progress) {
                              if (progress == null) return child;
                              return Container(
                                color: const Color(0xFFEFF2F7),
                                alignment: Alignment.center,
                                child: const CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Color(0xFF6574CD),
                                ),
                              );
                            },
                            errorBuilder: (context, error, stackTrace) =>
                                const ColoredBox(
                                  color: Color(0xFFEFF2F7),
                                  child: Center(
                                    child: Icon(
                                      Icons.image_not_supported_outlined,
                                      color: Color(0xFF8490A3),
                                      size: 36,
                                    ),
                                  ),
                                ),
                          ),
                          Positioned(
                            left: 12,
                            bottom: 12,
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.black.withValues(alpha: 0.58),
                                borderRadius: BorderRadius.circular(99),
                              ),
                              child: Text(
                                'CLIP  ${index + 1}',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 10,
                                  fontWeight: FontWeight.w900,
                                  letterSpacing: 0.8,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              SizedBox(
                height: 54,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: movies.length,
                  separatorBuilder: (context, index) =>
                      const SizedBox(width: 8),
                  itemBuilder: (context, index) {
                    final selected = widget.movieIndex == index;
                    return GestureDetector(
                      onTap: () => _goTo(index),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 180),
                        width: selected ? 78 : 64,
                        padding: const EdgeInsets.all(3),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: selected
                                ? const Color(0xFF6574CD)
                                : Colors.transparent,
                            width: 2,
                          ),
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: Image.network(
                            movies[index],
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) =>
                                const ColoredBox(
                                  color: Color(0xFFEFF2F7),
                                  child: Icon(
                                    Icons.image_not_supported_outlined,
                                    size: 18,
                                  ),
                                ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
