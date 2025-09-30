// lib/screens/home_screen.dart
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/music_item.dart';
import '../database_helper.dart';
import 'now_playing_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late Future<List<MusicItem>> _allSongsFuture;
  final DatabaseHelper _dbHelper = DatabaseHelper();

  @override
  void initState() {
    super.initState();
    _allSongsFuture = _dbHelper.getAllSongs();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black.withAlpha((255 * 0.95).round()),
      body: FutureBuilder<List<MusicItem>>(
        future: _allSongsFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Center(child: CircularProgressIndicator(color: Colors.purpleAccent[100]));
          } else if (snapshot.hasError) {
            print("HomeScreen FutureBuilder Hata: ${snapshot.error}");
            return Center(child: Text('Şarkılar yüklenemedi!', style: const TextStyle(color: Colors.white)));
          } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(child: Text('Henüz hiç şarkı yok.', style: TextStyle(color: Colors.white)));
          } else {
            final allSongsFromSnapshot = snapshot.data!;
            List<MusicItem> newReleasesListToShow = [];
            List<MusicItem> madeForYouListToShow = [];

            if (allSongsFromSnapshot.length >= 4) {
              newReleasesListToShow = allSongsFromSnapshot.sublist(0, 4);
              if (allSongsFromSnapshot.length >= 8) {
                madeForYouListToShow = allSongsFromSnapshot.sublist(4, 8);
              } else {
                madeForYouListToShow = allSongsFromSnapshot.sublist(4);
              }
            } else {
              newReleasesListToShow = allSongsFromSnapshot;
            }

            return SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  if (newReleasesListToShow.isNotEmpty) ...[
                    _buildSectionTitle('Yeni Çıkanlar'),
                    _buildHorizontalMusicList(newReleasesListToShow),
                    const SizedBox(height: 24),
                  ],
                  if (madeForYouListToShow.isNotEmpty) ...[
                    _buildSectionTitle('Sana Özel'),
                    _buildHorizontalMusicList(madeForYouListToShow),
                    const SizedBox(height: 24),
                  ],
                  if (newReleasesListToShow.isEmpty && madeForYouListToShow.isEmpty)
                     const Center(child: Text('Gösterilecek şarkı bulunamadı.', style: TextStyle(color: Colors.white, fontSize: 16))),
                ],
              ),
            );
          }
        },
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12.0, top: 8.0),
      child: Text(title, style: GoogleFonts.montserrat(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.white)),
    );
  }

  Widget _buildHorizontalMusicList(List<MusicItem> musicList) {
    return SizedBox(
      height: 220,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        itemCount: musicList.length,
        itemBuilder: (BuildContext context, int index) {
          final item = musicList[index];
          return _buildMusicCard(item, context);
        },
      ),
    );
  }

  Widget _buildMusicCard(MusicItem item, BuildContext context) {
    return GestureDetector(
      onTap: () {
        Navigator.push(context, MaterialPageRoute(builder: (context) => NowPlayingScreen(musicItem: item)));
      },
      child: Container(
        width: 160,
        margin: const EdgeInsets.only(right: 16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            ClipRRect(
              borderRadius: BorderRadius.circular(8.0),
              child: (item.imageUrl != null && item.imageUrl!.isNotEmpty)
                  ? Image.asset( 
                      item.imageUrl!,
                      height: 150, width: 150, fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) => Container(height: 150, width: 150, color: Colors.grey[800], child: Icon(Icons.broken_image, color: Colors.grey[600], size: 50)),
                    )
                  : Container(height: 150, width: 150, color: Colors.grey[800], child: Icon(Icons.music_note, color: Colors.grey[600], size: 50)),
            ),
            const SizedBox(height: 8),
            Text(item.title, style: GoogleFonts.montserrat(color: Colors.white, fontWeight: FontWeight.w600, fontSize: 15), maxLines: 1, overflow: TextOverflow.ellipsis),
            Text(item.artist, style: GoogleFonts.montserrat(color: Colors.grey[400], fontSize: 13), maxLines: 1, overflow: TextOverflow.ellipsis),
          ],
        ),
      ),
    );
  }
}