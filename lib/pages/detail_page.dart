import 'package:carousel_slider/carousel_slider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_apps/models/pokemon.dart';
import 'package:flutter_apps/widgets/type_chip.dart';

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

  Color _typeColor() {
    if (type.contains('Water')) return Colors.blue;
    if (type.contains('Poison')) return Colors.purple;
    if (type.contains('Grass')) return Colors.green;
    if (type.contains('Electric')) return Colors.amber;
    if (type.contains('Dragon')) return Colors.indigo;
    if (type.contains('Fire')) return Colors.red;
    if (type.contains('Ice')) return Colors.teal;
    if (type.contains('Normal')) return Colors.grey;
    if (type.contains('Fighting')) return Colors.orange;
    return Colors.amber;
  }

  @override
  State<DetailPage> createState() => _DetailPageState();
}

class _DetailPageState extends State<DetailPage> {
  late bool _isFavorite;
  bool _isShiny = false;
  bool _canPop = false;

  @override
  void initState() {
    super.initState();
    _isFavorite = widget.isFavorite;
  }

  // Method khusus untuk penanganan kembali (back)
  void _handleBack() {
    if (_canPop) return;
    setState(() {
      _canPop = true;
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        Navigator.pop(context, _isFavorite);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    int current = 0;
    final CarouselSliderController controller = CarouselSliderController();
    final pokemon = widget.pokemon;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: ((didPop, result) {
        if (didPop) return;
        _handleBack();
      }),
      child: Scaffold(
        appBar: AppBar(
          title: Text(
            pokemon.name,
            style: TextStyle(
              fontFamily: 'PokemonHollow',
              fontWeight: FontWeight.w900,
              fontSize: 32,
            ),
          ),
          leading: IconButton(
            onPressed: () {
              Navigator.pop(context, _isFavorite);
            },
            icon: Icon(Icons.arrow_back_outlined),
          ),
          backgroundColor: widget._typeColor().withValues(alpha: 0.2),
          actions: [
            IconButton(
              tooltip: _isShiny ? 'Normal mode' : 'Plot twist: shiny mode',
              onPressed: () {
                setState(() => _isShiny = !_isShiny);
                ScaffoldMessenger.of(context)
                  ..hideCurrentSnackBar()
                  ..showSnackBar(
                    SnackBar(
                      content: Text(
                        _isShiny
                            ? 'PLOT TWIST! Shiny ${pokemon.name} appeared!'
                            : '${pokemon.name} returned to normal mode',
                      ),
                      behavior: SnackBarBehavior.floating,
                      duration: const Duration(seconds: 2),
                    ),
                  );
              },
              icon: Icon(
                _isShiny ? Icons.auto_awesome : Icons.auto_awesome_outlined,
                color: _isShiny ? const Color(0xFFFFC928) : Colors.grey,
              ),
            ),
            IconButton(
              onPressed: () {
                setState(() {
                  _isFavorite = !_isFavorite;
                });
              },
              icon: _isFavorite
                  ? Icon(Icons.favorite, color: Colors.pink)
                  : Icon(Icons.favorite_border_rounded, color: Colors.grey),
            ),
            SizedBox(width: 15),
          ],
          centerTitle: true,
        ),
        body: LayoutBuilder(
          builder: (context, constraints) {
            if (constraints.maxWidth > 768) {
              return Row(
                children: [
                  // Expanded Image
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: Hero(
                        tag: pokemon.name,
                        child: ClipRRect(
                          borderRadius: BorderRadiusGeometry.circular(40),
                          child: Stack(
                            fit: StackFit.expand,
                            children: [
                              ColorFiltered(
                                colorFilter: _isShiny
                                    ? const ColorFilter.mode(
                                        Color(0x66FFC928),
                                        BlendMode.screen,
                                      )
                                    : const ColorFilter.mode(
                                        Colors.transparent,
                                        BlendMode.srcOver,
                                      ),
                                child: Image.asset(
                                  pokemon.image,
                                  fit: BoxFit.cover,
                                ),
                              ),
                              if (_isShiny)
                                const DecoratedBox(
                                  decoration: BoxDecoration(
                                    gradient: RadialGradient(
                                      colors: [
                                        Color(0x55FFFFFF),
                                        Color(0x33FFC928),
                                        Colors.transparent,
                                      ],
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                  // Expanded Profile
                  Expanded(
                    child: SingleChildScrollView(
                      child: Padding(
                        padding: const EdgeInsets.all(12.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              pokemon.name,
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 24,
                                color: Colors.black,
                                fontFamily: "Montserrat",
                              ),
                            ),
                            SizedBox(height: 15),
                            TypeChip(type: pokemon.type),
                            SizedBox(height: 15),
                            Text(
                              'Base Power: ${pokemon.basePower}',
                              style: TextStyle(
                                fontSize: 17,
                                fontWeight: FontWeight.bold,
                                color: Colors.black,
                                fontFamily: "Poppins",
                              ),
                            ),
                            SizedBox(height: 15),
                            Text(
                              'Deskripsi',
                              style: TextStyle(
                                fontSize: 19,
                                fontWeight: FontWeight.bold,
                                fontFamily: "Poppins",
                              ),
                            ),
                            SizedBox(height: 3),
                            Text(
                              pokemon.description,
                              textAlign: TextAlign.justify,
                              style: TextStyle(fontSize: 15),
                            ),
                            SizedBox(height: 15),
                            // SKILLS
                            Text(
                              'Skill',
                              style: TextStyle(
                                fontSize: 19,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            SizedBox(height: 5),
                            // LIST SKILLS
                            Row(
                              children: [
                                Wrap(
                                  children: pokemon.skills
                                      .map(
                                        (e) => Container(
                                          padding: EdgeInsets.all(10),
                                          margin: EdgeInsets.symmetric(
                                            vertical: 6,
                                            horizontal: 6,
                                          ),
                                          decoration: BoxDecoration(
                                            color: Colors.white,
                                            borderRadius: BorderRadius.only(
                                              bottomRight: Radius.circular(30),
                                              topLeft: Radius.circular(30),
                                            ),
                                            border: Border.all(
                                              color: widget._typeColor(),
                                              width: 2,
                                              style: BorderStyle.solid,
                                            ),
                                          ),
                                          child: Row(
                                            children: [
                                              Icon(Icons.star),
                                              SizedBox(width: 5),
                                              Text(e),
                                            ],
                                          ),
                                        ),
                                      )
                                      .toList(),
                                ),
                              ],
                            ),
                            SizedBox(height: 5),
                            // SLIDER MOVIES
                            CarouselSlider.builder(
                              options: CarouselOptions(
                                aspectRatio: 2.0,
                                enlargeCenterPage: false,
                                viewportFraction: 1,
                              ),
                              itemCount: pokemon.movies.length ~/ 2,
                              itemBuilder: (context, index, realIdx) {
                                final int first = index * 2;
                                final int second = first + 1;
                                return Row(
                                  children: [first, second].map((idx) {
                                    return Expanded(
                                      flex: 1,
                                      child: Container(
                                        margin: EdgeInsets.symmetric(
                                          horizontal: 10,
                                        ),
                                        child: Image.network(
                                          pokemon.movies[idx],
                                          fit: BoxFit.cover,
                                        ),
                                      ),
                                    );
                                  }).toList(),
                                );
                              },
                            ),

                            Row(children: []),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              );
            } else {
              return SingleChildScrollView(
                child: Column(
                  children: <Widget>[
                    Padding(
                      padding: EdgeInsetsGeometry.symmetric(horizontal: 14.0),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(10),
                        child: Stack(
                          alignment: Alignment.topRight,
                          children: [
                            ColorFiltered(
                              colorFilter: _isShiny
                                  ? const ColorFilter.mode(
                                      Color(0x66FFC928),
                                      BlendMode.screen,
                                    )
                                  : const ColorFilter.mode(
                                      Colors.transparent,
                                      BlendMode.srcOver,
                                    ),
                              child: Image.asset(
                                pokemon.image,
                                width: double.infinity,
                                fit: BoxFit.cover,
                              ),
                            ),
                            if (_isShiny)
                              const Padding(
                                padding: EdgeInsets.all(12),
                                child: Icon(
                                  Icons.auto_awesome,
                                  color: Color(0xFFFFC928),
                                  size: 32,
                                  shadows: [
                                    Shadow(
                                      color: Colors.black45,
                                      blurRadius: 6,
                                    ),
                                  ],
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                    Container(
                      margin: EdgeInsetsDirectional.only(
                        start: 14,
                        end: 14,
                        top: 20,
                      ),
                      padding: EdgeInsets.symmetric(
                        horizontal: 14.0,
                        vertical: 12,
                      ),
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: Colors.black12,
                        borderRadius: BorderRadius.circular(10.0),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            pokemon.name,
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 24,
                              color: Colors.black,
                            ),
                          ),
                          SizedBox(height: 15),
                          Container(
                            padding: EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.blueAccent.withValues(alpha: 0.3),
                              borderRadius: BorderRadius.circular(999),
                              border: Border.all(
                                color: Colors.blue,
                                width: 1,
                                style: BorderStyle.solid,
                              ),
                            ),
                            child: Text(
                              pokemon.type,
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          SizedBox(height: 15),
                          Text(
                            'Base Power: ${pokemon.basePower}',
                            style: TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.bold,
                              color: Colors.black,
                            ),
                          ),
                          SizedBox(height: 15),
                          Text(
                            'Deskripsi',
                            style: TextStyle(
                              fontSize: 19,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          SizedBox(height: 3),
                          Text(
                            pokemon.description,
                            textAlign: TextAlign.justify,
                            style: TextStyle(fontSize: 15),
                          ),
                          SizedBox(height: 15),
                          Text(
                            'Skill',
                            style: TextStyle(
                              fontSize: 19,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          SizedBox(height: 5),
                          Wrap(
                            children: pokemon.skills
                                .map(
                                  (e) => Padding(
                                    padding: const EdgeInsets.all(8.0),
                                    child: Container(
                                      padding: EdgeInsets.all(4),
                                      margin: EdgeInsets.symmetric(vertical: 4),
                                      decoration: BoxDecoration(
                                        color: Colors.white,
                                        borderRadius: BorderRadius.circular(20),
                                        border: Border.all(
                                          width: 0.1,
                                          color: Colors.black,
                                          style: BorderStyle.solid,
                                        ),
                                      ),
                                      child: Row(
                                        children: [
                                          Icon(Icons.star),
                                          SizedBox(width: 5),
                                          Text(e),
                                        ],
                                      ),
                                    ),
                                  ),
                                )
                                .toList(),
                          ),
                          SizedBox(height: 15),
                          SizedBox(
                            width: double.infinity,
                            child: CarouselSlider(
                              items: pokemon.movies.map((toElement) {
                                return Builder(
                                  builder: (BuildContext context) {
                                    return Container(
                                      width: MediaQuery.of(context).size.width,
                                      margin: EdgeInsets.symmetric(
                                        horizontal: 5.0,
                                      ),
                                      child: ClipRRect(
                                        borderRadius:
                                            BorderRadiusGeometry.circular(25),
                                        child: Image.network(
                                          toElement,
                                          fit: BoxFit.cover,
                                        ),
                                      ),
                                    );
                                  },
                                );
                              }).toList(),
                              carouselController: controller,
                              options: CarouselOptions(
                                autoPlay: true,
                                enlargeCenterPage: true,
                                aspectRatio: 2.0,
                                onPageChanged: (index, reason) {
                                  setState(() {
                                    current = index;
                                  });
                                },
                              ),
                            ),
                          ),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: pokemon.movies.asMap().entries.map((
                              entry,
                            ) {
                              return GestureDetector(
                                onTap: () =>
                                    controller.animateToPage(entry.key),
                                child: Container(
                                  width: 12.0,
                                  height: 12.0,
                                  margin: EdgeInsets.symmetric(
                                    vertical: 8.0,
                                    horizontal: 4.0,
                                  ),
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color:
                                        (Theme.of(context).brightness ==
                                                    Brightness.dark
                                                ? Colors.white
                                                : Colors.black)
                                            .withValues(
                                              alpha: current == entry.key
                                                  ? 0.9
                                                  : 0.4,
                                            ),
                                  ),
                                ),
                              );
                            }).toList(),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            }
          },
        ),
        // body:
      ),
    );
  }
}
