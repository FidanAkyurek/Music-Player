// lib/screens/search_screen.dart
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final TextEditingController _searchController = TextEditingController();

  
  final List<Map<String, dynamic>> popularGenres = [
    {'name': 'Pop', 'color': Colors.pinkAccent, 'icon': Icons.music_note},
    {'name': 'Rock', 'color': Colors.redAccent, 'icon': Icons.graphic_eq}, 
    {'name': 'Hip Hop', 'color': Colors.orangeAccent, 'icon': Icons.headset_mic},
    {'name': 'Elektronik', 'color': Colors.blueAccent, 'icon': Icons.album},
    {'name': 'Klasik', 'color': Colors.greenAccent, 'icon': Icons.piano},
    {'name': 'Jazz', 'color': Colors.tealAccent, 'icon': Icons.music_video},
  ];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black.withAlpha((255 * 0.95).round()),
      body: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: <Widget>[
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: _buildSearchBar(),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
              child: Text(
                'Popüler Türler',
                style: GoogleFonts.montserrat(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.all(16.0),
            sliver: SliverGrid(
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                mainAxisSpacing: 16.0,
                crossAxisSpacing: 16.0,
                childAspectRatio: 2.5 / 1,
              ),
              delegate: SliverChildBuilderDelegate(
                (BuildContext context, int index) {
                  final genre = popularGenres[index];
                  return _buildGenreCard(
                    genre['name'] as String,
                    genre['color'] as Color,
                    genre['icon'] as IconData,
                  );
                },
                childCount: popularGenres.length,
              ),
            ),
          ),
          
        ],
      ),
    );
  }

  Widget _buildSearchBar() {
    return TextField(
      controller: _searchController,
      style: GoogleFonts.montserrat(color: Colors.white, fontSize: 16),
      decoration: InputDecoration(
        hintText: 'Ne dinlemek istersin?',
        hintStyle: GoogleFonts.montserrat(color: Colors.grey[500]),
        prefixIcon: Icon(Icons.search, color: Colors.grey[500]),
        filled: true,
        fillColor: Colors.grey[850]?.withAlpha((255 * 0.8).round()),
        contentPadding: const EdgeInsets.symmetric(vertical: 15.0, horizontal: 20.0),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(30.0),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(30.0),
          borderSide: BorderSide(color: Colors.purpleAccent[100]!, width: 1.5),
        ),
      ),
      onChanged: (value) {
        setState(() {});
      },
      onSubmitted: (value) {
        print('Aranan: $value'); 
      },
    );
  }

  Widget _buildGenreCard(String name, Color color, IconData icon) {
    return GestureDetector(
      onTap: () {
        
        print('$name türüne tıklandı'); 
      },
      child: Container(
        decoration: BoxDecoration(
          
          color: color.withAlpha((255 * 0.7).round()),
          borderRadius: BorderRadius.circular(8.0),
        ),
        child: Stack(
          children: [
            Padding(
              padding: const EdgeInsets.all(12.0),
              child: Text(
                name,
                style: GoogleFonts.montserrat(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
            ),
            Positioned(
              right: -5,
              top: -15,
              child: Transform.rotate(
                angle: -0.3,
                child: Icon(
                  icon,
                  
                  color: Colors.white.withAlpha((255 * 0.2).round()),
                  size: 60,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}