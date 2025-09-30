// lib/screens/library_screen.dart
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/playlist_item.dart';
import '../database_helper.dart';
import 'playlist_detail_screen.dart';

class LibraryScreen extends StatefulWidget {
  const LibraryScreen({super.key});

  @override
  State<LibraryScreen> createState() => _LibraryScreenState();
}

class _LibraryScreenState extends State<LibraryScreen> {
  late Future<List<PlaylistItem>> _playlistsFuture;
  final DatabaseHelper _dbHelper = DatabaseHelper();

  @override
  void initState() {
    super.initState();
    _loadPlaylists();
  }

  void _loadPlaylists() {
    setState(() {
      _playlistsFuture = _dbHelper.getAllPlaylists();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black.withAlpha((255 * 0.95).round()),
      body: FutureBuilder<List<PlaylistItem>>(
        future: _playlistsFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Center(child: CircularProgressIndicator(color: Colors.purpleAccent[100]));
          } else if (snapshot.hasError) {
            return Center(child: Text('Çalma listeleri yüklenemedi: ${snapshot.error}', style: const TextStyle(color: Colors.white)));
          } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return _buildEmptyOrLoadedContent([]);
          } else {
            final playlists = snapshot.data!;
            return _buildEmptyOrLoadedContent(playlists);
          }
        },
      ),
    );
  }

  Widget _buildEmptyOrLoadedContent(List<PlaylistItem> playlists) {
    return ListView(
      physics: const BouncingScrollPhysics(),
      children: <Widget>[
        _buildFilterChips(context),
        const SizedBox(height: 16),
        _buildCreatePlaylistTile(context),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
          child: Text('Çalma Listelerin', style: GoogleFonts.montserrat(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white)),
        ),
        if (playlists.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 20.0),
            child: Text('Henüz hiç çalma listen yok.\nYukarıdan yeni bir tane oluşturabilirsin!', textAlign: TextAlign.center, style: GoogleFonts.montserrat(color: Colors.grey[400], fontSize: 15)),
          )
        else
          ...playlists.map((playlist) => _buildPlaylistItem(playlist, context)),
        const SizedBox(height: 80),
      ],
    );
  }

  Widget _buildFilterChips(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
      child: Wrap(
        spacing: 8.0, runSpacing: 8.0,
        children: <Widget>[
          ElevatedButton(onPressed: () {}, style: ElevatedButton.styleFrom(backgroundColor: Colors.purpleAccent[100]?.withAlpha((255 * 0.7).round()), foregroundColor: Colors.white, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)), padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8)), child: Text('Çalma Listeleri', style: GoogleFonts.montserrat(fontWeight: FontWeight.w500))),
          OutlinedButton(onPressed: () {}, style: OutlinedButton.styleFrom(foregroundColor: Colors.grey[400], side: BorderSide(color: Colors.grey[700]!), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)), padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8)), child: Text('Sanatçılar', style: GoogleFonts.montserrat(fontWeight: FontWeight.w500))),
          OutlinedButton(onPressed: () {}, style: OutlinedButton.styleFrom(foregroundColor: Colors.grey[400], side: BorderSide(color: Colors.grey[700]!), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)), padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8)), child: Text('Albümler', style: GoogleFonts.montserrat(fontWeight: FontWeight.w500))),
        ],
      ),
    );
  }

  Widget _buildCreatePlaylistTile(BuildContext context) {
    return ListTile(
      leading: Container(width: 50, height: 50, color: Colors.grey[800], child: Icon(Icons.add, color: Colors.purpleAccent[100], size: 30)),
      title: Text('Yeni Çalma Listesi Oluştur', style: GoogleFonts.montserrat(color: Colors.white, fontWeight: FontWeight.w500)),
      onTap: () { print('Yeni çalma listesi oluştur tıklandı'); },
    );
  }

  Widget _buildPlaylistItem(PlaylistItem playlist, BuildContext context) {
    return ListTile(
      leading: ClipRRect(
        borderRadius: BorderRadius.circular(4.0),
        child: (playlist.imageUrl != null && playlist.imageUrl!.isNotEmpty)
            ? Image.asset( 
                playlist.imageUrl!,
                width: 50, height: 50, fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) => Container(width: 50, height: 50, color: Colors.grey[800], child: Icon(Icons.queue_music, color: Colors.grey[600])),
              )
            : Container(width: 50, height: 50, color: Colors.grey[800], child: Icon(Icons.queue_music, color: Colors.grey[600])),
      ),
      title: Text(playlist.name, style: GoogleFonts.montserrat(color: Colors.white, fontWeight: FontWeight.w600), maxLines: 1, overflow: TextOverflow.ellipsis),
      subtitle: Text('${playlist.songCount ?? 0} şarkı', style: GoogleFonts.montserrat(color: Colors.grey[400])),
      trailing: Icon(Icons.more_vert, color: Colors.grey[600]),
      onTap: () {
        Navigator.push(context, MaterialPageRoute(builder: (context) => PlaylistDetailScreen(playlistId: playlist.id, playlistName: playlist.name)));
      },
    );
  }
}