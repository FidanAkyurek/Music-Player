// lib/screens/playlist_detail_screen.dart
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/music_item.dart';
import '../database_helper.dart';
import 'now_playing_screen.dart'; 

class PlaylistDetailScreen extends StatefulWidget {
  final String playlistId;
  final String playlistName;

  const PlaylistDetailScreen({
    super.key,
    required this.playlistId,
    required this.playlistName,
  });

  @override
  State<PlaylistDetailScreen> createState() => _PlaylistDetailScreenState();
}

class _PlaylistDetailScreenState extends State<PlaylistDetailScreen> {
  late Future<List<MusicItem>> _songsInPlaylistFuture;
  final DatabaseHelper _dbHelper = DatabaseHelper();

  @override
  void initState() {
    super.initState();
    _loadSongsInPlaylist();
  }

  void _loadSongsInPlaylist() {
    setState(() {
      _songsInPlaylistFuture = _dbHelper.getSongsForPlaylist(widget.playlistId);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black.withAlpha((255 * 0.95).round()),
      appBar: AppBar(
        title: Text(
          widget.playlistName,
          style: GoogleFonts.montserrat(fontWeight: FontWeight.w500),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: FutureBuilder<List<MusicItem>>(
        future: _songsInPlaylistFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Center(child: CircularProgressIndicator(color: Colors.purpleAccent[100]));
          } else if (snapshot.hasError) {
            return Center(child: Text('Şarkılar yüklenemedi: ${snapshot.error}', style: const TextStyle(color: Colors.white)));
          } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return Center(
              child: Text(
                'Bu çalma listesinde henüz şarkı yok.',
                style: GoogleFonts.montserrat(color: Colors.grey[400], fontSize: 16),
                textAlign: TextAlign.center,
              ),
            );
          } else {
            final songs = snapshot.data!;
            return ListView.builder(
              physics: const BouncingScrollPhysics(),
              itemCount: songs.length,
              itemBuilder: (context, index) {
                final song = songs[index];
                return ListTile(
                  leading: (song.imageUrl != null && song.imageUrl!.isNotEmpty)
                      ? ClipRRect(
                          borderRadius: BorderRadius.circular(4.0),
                          child: Image.network(
                            song.imageUrl!,
                            width: 50, height: 50, fit: BoxFit.cover,
                            errorBuilder: (ctx, err, st) => Container(width: 50, height: 50, color: Colors.grey[800], child: const Icon(Icons.music_note, color: Colors.white54)),
                          ),
                        )
                      : Container(width: 50, height: 50, color: Colors.grey[800], child: const Icon(Icons.music_note, color: Colors.white54)),
                  title: Text(
                    song.title,
                    style: GoogleFonts.montserrat(color: Colors.white, fontWeight: FontWeight.w600),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  subtitle: Text(
                    song.artist,
                    style: GoogleFonts.montserrat(color: Colors.grey[400]),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  trailing: IconButton(
                    icon: Icon(Icons.more_vert, color: Colors.grey[600]),
                    onPressed: () {
                      
                    },
                  ),
                  
                  onTap: () {                    
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => NowPlayingScreen(musicItem: song), 
                      ),
                    );
                  },
                );
              },
            );
          }
        },
      ),
    );
  }
}