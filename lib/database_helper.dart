// lib/database_helper.dart
import 'dart:async';
import 'dart:io';
import 'package:path/path.dart';
import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart';

import '../models/music_item.dart'; 
import '../models/playlist_item.dart';

class DatabaseHelper {
  

  static final DatabaseHelper _instance = DatabaseHelper._internal();
  factory DatabaseHelper() => _instance;
  DatabaseHelper._internal();

  static Database? _database;
  static const String _dbName = 'fidify_music.db';
  static const String tableSongs = 'songs';
  static const String tablePlaylists = 'playlists';
  static const String tablePlaylistSongs = 'playlist_songs';
  static const int _dbVersion = 3; 

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    Directory documentsDirectory = await getApplicationDocumentsDirectory();
    String path = join(documentsDirectory.path, _dbName);
    return await openDatabase(
      path,
      version: _dbVersion,
      onCreate: _onCreate,
      onUpgrade: _onUpgrade,
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    await _createTables(db);
    print("Veritabanı ve tablolar oluşturuldu! (onCreate v$_dbVersion)");
    await _insertInitialData(db);
  }

  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    print("Veritabanı yükseltiliyor: $oldVersion -> $newVersion");
    if (oldVersion < 2) {
      try {
        await db.execute("ALTER TABLE $tableSongs ADD COLUMN audioUrl TEXT;");
        print("songs tablosuna audioUrl sütunu eklendi (eski).");
      } catch (e) { print("audioUrl sütunu eklenirken hata veya zaten var: $e"); }
    }
    if (oldVersion < 3) {
      try {
        await db.execute("ALTER TABLE $tableSongs ADD COLUMN audioAssetPath TEXT;");
        print("songs tablosuna audioAssetPath sütunu eklendi.");
      } catch (e) { print("audioAssetPath sütunu eklenirken hata veya zaten var: $e"); }
    }
  }

  Future<void> _createTables(Database db) async {
     await db.execute('''
      CREATE TABLE $tableSongs (
        id TEXT PRIMARY KEY, title TEXT NOT NULL, artist TEXT NOT NULL,
        album TEXT, imageUrl TEXT, duration INTEGER,
        audioAssetPath TEXT  -- audioUrl yerine audioAssetPath
      )
    ''');
    await db.execute(''' CREATE TABLE $tablePlaylists (id TEXT PRIMARY KEY, name TEXT NOT NULL, imageUrl TEXT, description TEXT) ''');
    await db.execute(''' CREATE TABLE $tablePlaylistSongs (playlist_id TEXT NOT NULL, song_id TEXT NOT NULL, date_added INTEGER, FOREIGN KEY (playlist_id) REFERENCES $tablePlaylists (id) ON DELETE CASCADE, FOREIGN KEY (song_id) REFERENCES $tableSongs (id) ON DELETE CASCADE, PRIMARY KEY (playlist_id, song_id)) ''');
  }


  
  Future<void> _insertInitialData(Database db) async {
    List<MusicItem> initialSongs = [
      const MusicItem(id: 's1', title: 'FE!N', artist: 'Travis Scott', album: 'UTOPIA', imageUrl: 'assets/images/feinfoto.jpg', duration: 180, audioAssetPath: 'audio/fein.mp3'),
      const MusicItem(id: 's2', title: 'Bitti Masal', artist: 'Çağan Şengül', album: 'KHALAS', imageUrl: 'assets/images/bittimasalfoto.jpg', duration: 210, audioAssetPath: 'audio/bittimasal.mp3'),
      const MusicItem(id: 's3', title: 'The Box', artist: 'Roddy Ricch', album: 'Please Excuse Me for Being Antisocial', imageUrl: 'assets/images/theboxfoto.jpg', duration: 195, audioAssetPath: 'audio/thebox.mp3'),
      const MusicItem(id: 's4', title: 'Hatırla', artist: 'Revart', album: 'Single', imageUrl: 'assets/images/hatirlafoto.jpg', duration: 200, audioAssetPath: 'audio/hatirla.mp3'),
      const MusicItem(id: 's5', title: 'Happier', artist: 'Marshmello ft. Bastille', album: 'Happier', imageUrl: 'assets/images/happierfoto.jpg', duration: 220, audioAssetPath: 'audio/happier.mp3'),
      const MusicItem(id: 's6', title: 'Party Monster', artist: 'The Weeknd', album: 'Starboy', imageUrl: 'assets/images/partymonsterfoto.jpg', duration: 240, audioAssetPath: 'audio/partymonster.mp3'),
      const MusicItem(id: 's7', title: 'Temperature', artist: 'Sean Paul', album: 'The Trinity', imageUrl: 'assets/images/temperaturefoto.jpg', duration: 190, audioAssetPath: 'audio/temperature.mp3'),
      const MusicItem(id: 's8', title: 'Butterfly Effect', artist: 'Travis Scott', album: 'Astroworld', imageUrl: 'assets/images/butterflyeffectfoto.jpg', duration: 185, audioAssetPath: 'audio/butterflyeffect.mp3'),
    ];
    for (var song in initialSongs) {
      await db.insert(tableSongs, song.toMap(), conflictAlgorithm: ConflictAlgorithm.replace);
    }

    List<PlaylistItem> initialPlaylists = [
      const PlaylistItem(id: 'pl1', name: 'Favorilerim ❤️', imageUrl: null, description: 'En sevdiğim şarkılar', songCount: 3),
      const PlaylistItem(id: 'pl2', name: '90\'lar Türkçe Pop', imageUrl: null, description: 'Unutulmaz 90lar hitleri', songCount: 2),
    ];
    for (var playlist in initialPlaylists) {
      await db.insert(tablePlaylists, playlist.toMap(), conflictAlgorithm: ConflictAlgorithm.replace);
    }

    
    await db.insert(tablePlaylistSongs, {'playlist_id': 'pl1', 'song_id': 's1', 'date_added': DateTime.now().millisecondsSinceEpoch});
    await db.insert(tablePlaylistSongs, {'playlist_id': 'pl1', 'song_id': 's3', 'date_added': DateTime.now().millisecondsSinceEpoch});
    await db.insert(tablePlaylistSongs, {'playlist_id': 'pl1', 'song_id': 's5', 'date_added': DateTime.now().millisecondsSinceEpoch});
    await db.insert(tablePlaylistSongs, {'playlist_id': 'pl2', 'song_id': 's2', 'date_added': DateTime.now().millisecondsSinceEpoch});
    await db.insert(tablePlaylistSongs, {'playlist_id': 'pl2', 'song_id': 's4', 'date_added': DateTime.now().millisecondsSinceEpoch});

    print("Örnek veriler (audioAssetPath'ler ile) güncellendi.");
  }
  

  
  Future<int> insertSong(MusicItem song) async { Database db = await database; return await db.insert(tableSongs, song.toMap(), conflictAlgorithm: ConflictAlgorithm.replace); }
  Future<List<MusicItem>> getAllSongs() async { Database db = await database; final List<Map<String, dynamic>> maps = await db.query(tableSongs); if (maps.isEmpty) return []; return List.generate(maps.length, (i) => MusicItem.fromMap(maps[i])); }
  Future<MusicItem?> getSongById(String id) async { Database db = await database; final List<Map<String, dynamic>> maps = await db.query(tableSongs, where: 'id = ?', whereArgs: [id]); if (maps.isNotEmpty) return MusicItem.fromMap(maps.first); return null; }
  Future<int> insertPlaylist(PlaylistItem playlist) async { Database db = await database; return await db.insert(tablePlaylists, playlist.toMap(), conflictAlgorithm: ConflictAlgorithm.replace); }
  Future<List<PlaylistItem>> getAllPlaylists() async { Database db = await database; final List<Map<String, dynamic>> maps = await db.query(tablePlaylists); if (maps.isEmpty) return []; List<PlaylistItem> playlists = []; for (var map in maps) { final songCountResult = await db.rawQuery('SELECT COUNT(*) as count FROM $tablePlaylistSongs WHERE playlist_id = ?', [map['id'] as String]); int songCount = 0; if (songCountResult.isNotEmpty) { songCount = Sqflite.firstIntValue(songCountResult) ?? 0; } playlists.add(PlaylistItem.fromMap({...map, 'songCount': songCount})); } return playlists; }
  Future<void> addSongToPlaylist(String playlistId, String songId) async { Database db = await database; await db.insert(tablePlaylistSongs, {'playlist_id': playlistId, 'song_id': songId, 'date_added': DateTime.now().millisecondsSinceEpoch}, conflictAlgorithm: ConflictAlgorithm.ignore); }
  Future<List<MusicItem>> getSongsForPlaylist(String playlistId) async { Database db = await database; final List<Map<String, dynamic>> playlistSongMaps = await db.query(tablePlaylistSongs, columns: ['song_id'], where: 'playlist_id = ?', whereArgs: [playlistId]); if (playlistSongMaps.isEmpty) return []; List<String> songIds = playlistSongMaps.map((e) => e['song_id'] as String).toList(); if (songIds.isEmpty) return []; String placeholders = List.filled(songIds.length, '?').join(','); final List<Map<String, dynamic>> songMaps = await db.query(tableSongs, where: 'id IN ($placeholders)', whereArgs: songIds); return List.generate(songMaps.length, (i) => MusicItem.fromMap(songMaps[i])); }

}