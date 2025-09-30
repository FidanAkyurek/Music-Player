// lib/screens/main_app_screen.dart
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'home_screen.dart';   
import 'search_screen.dart';
import 'library_screen.dart';

class MainAppScreen extends StatefulWidget {
  const MainAppScreen({super.key});

  @override
  State<MainAppScreen> createState() => _MainAppScreenState();
}

class _MainAppScreenState extends State<MainAppScreen> {
  int _selectedIndex = 0;

  static final List<Widget> _widgetOptions = <Widget>[
    HomeScreen(), 
    const SearchScreen(),
    const LibraryScreen(),
  ];

  static const List<String> _appBarTitles = <String>[
    'Fidify Ana Sayfa', 'Ara', 'Kitaplığın',
  ];

  void _onItemTapped(int index) {
    setState(() { _selectedIndex = index; });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_appBarTitles[_selectedIndex], style: GoogleFonts.montserrat(fontWeight: FontWeight.w500)),
        backgroundColor: Colors.grey[900]?.withAlpha((255 * 0.5).round()),
        elevation: 0,
      ),
      body: IndexedStack(index: _selectedIndex, children: _widgetOptions),
      bottomNavigationBar: BottomNavigationBar(
        items: const <BottomNavigationBarItem>[
          BottomNavigationBarItem(icon: Icon(Icons.home_outlined), activeIcon: Icon(Icons.home), label: 'Ana Sayfa'),
          BottomNavigationBarItem(icon: Icon(Icons.search_outlined), activeIcon: Icon(Icons.search), label: 'Ara'),
          BottomNavigationBarItem(icon: Icon(Icons.library_music_outlined), activeIcon: Icon(Icons.library_music), label: 'Kitaplığın'),
        ],
        currentIndex: _selectedIndex,
        selectedItemColor: Colors.purpleAccent[100],
        unselectedItemColor: Colors.grey[600],
        backgroundColor: Colors.black.withAlpha((255 * 0.9).round()),
        type: BottomNavigationBarType.fixed,
        elevation: 5,
        onTap: _onItemTapped,
      ),
    );
  }
}