// lib/models/music_item.dart
class MusicItem {
  final String id;
  final String title;
  final String artist;
  final String? album;
  final String? imageUrl; 
  final int? duration;   
  final String? audioAssetPath; 

  const MusicItem({
    required this.id,
    required this.title,
    required this.artist,
    this.album,
    this.imageUrl,
    this.duration,
    this.audioAssetPath, 
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'artist': artist,
      'album': album,
      'imageUrl': imageUrl,
      'duration': duration,
      'audioAssetPath': audioAssetPath, 
    };
  }

  factory MusicItem.fromMap(Map<String, dynamic> map) {
    return MusicItem(
      id: map['id'] as String,
      title: map['title'] as String,
      artist: map['artist'] as String,
      album: map['album'] as String?,
      imageUrl: map['imageUrl'] as String?,
      duration: map['duration'] as int?,
      audioAssetPath: map['audioAssetPath'] as String?, 
    );
  }
}