// lib/models/playlist_item.dart
class PlaylistItem {
  final String id;
  final String name;
  final String? imageUrl;
  final String? description;
  final int? songCount;

  const PlaylistItem({
    required this.id,
    required this.name,
    this.imageUrl,
    this.description,
    this.songCount,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'imageUrl': imageUrl,
      'description': description,
      
    };
  }

  
  factory PlaylistItem.fromMap(Map<String, dynamic> map) {
    return PlaylistItem(
      id: map['id'] as String,
      name: map['name'] as String,
      imageUrl: map['imageUrl'] as String?,
      description: map['description'] as String?,
      songCount: map['songCount'] as int?, 
                                          
    );
  }
}