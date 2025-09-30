import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:audioplayers/audioplayers.dart';
import '../models/music_item.dart';

class NowPlayingScreen extends StatefulWidget {
  final MusicItem musicItem;

  const NowPlayingScreen({Key? key, required this.musicItem}) : super(key: key);

  @override
  State<NowPlayingScreen> createState() => _NowPlayingScreenState();
}

class _NowPlayingScreenState extends State<NowPlayingScreen> {
  final AudioPlayer _audioPlayer = AudioPlayer();
  PlayerState _playerState = PlayerState.stopped;
  Duration _duration = Duration.zero;
  Duration _position = Duration.zero;

  bool get _isPlaying => _playerState == PlayerState.playing;

  @override
  void initState() {
    super.initState();
    _initAudioPlayer();
    _playMusicFromAsset();
  }

  void _initAudioPlayer() {
    _audioPlayer.onPlayerStateChanged.listen((state) {
      if (mounted) setState(() => _playerState = state);
    });
    _audioPlayer.onDurationChanged.listen((d) {
      if (mounted) setState(() => _duration = d);
    });
    _audioPlayer.onPositionChanged.listen((p) {
      if (mounted) setState(() => _position = p);
    });
    _audioPlayer.onPlayerComplete.listen((event) {
      if (mounted) {
        setState(() {
          _position = _duration;
          _playerState = PlayerState.completed;
        });
      }
    });
  }

  Future<void> _playMusicFromAsset() async {
    try {
      final path = widget.musicItem.audioAssetPath;
      if (path != null && path.isNotEmpty) {
        await _audioPlayer.play(AssetSource(path)); 
      } else {
        debugPrint("audioAssetPath boş veya null.");
      }
    } catch (e) {
      debugPrint("Ses çalma hatası: $e");
    }
  }

  Future<void> _pauseMusic() async => await _audioPlayer.pause();
  Future<void> _resumeMusic() async => await _audioPlayer.resume();
  Future<void> _stopMusic() async => await _audioPlayer.stop();
  Future<void> _seekMusic(Duration position) async => await _audioPlayer.seek(position);

  @override
  void dispose() {
    _stopMusic();
    _audioPlayer.dispose();
    super.dispose();
  }

  void _togglePlayPause() {
    if (_isPlaying) {
      _pauseMusic();
    } else {
      if (_playerState == PlayerState.completed ||
          (_position >= _duration && _duration != Duration.zero)) {
        _seekMusic(Duration.zero);
        _playMusicFromAsset();
      } else {
        _resumeMusic();
      }
    }
  }

  String _formatDuration(Duration duration) {
    String twoDigits(int n) => n.toString().padLeft(2, '0');
    final minutes = twoDigits(duration.inMinutes.remainder(60));
    final seconds = twoDigits(duration.inSeconds.remainder(60));
    return '$minutes:$seconds';
  }

  @override
  Widget build(BuildContext context) {
    final image = widget.musicItem.imageUrl ?? '';
    final hasImage = image.isNotEmpty;
    final screenWidth = MediaQuery.of(context).size.width;
    final sliderValue = (_duration.inSeconds > 0)
        ? (_position.inSeconds / _duration.inSeconds).clamp(0.0, 1.0)
        : 0.0;

    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          hasImage
              ? Image.asset(
                  image,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => Container(color: Colors.grey[900]),
                )
              : Container(color: Colors.grey[900]),
          BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
            child: Container(color: Colors.black.withOpacity(0.6)),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Column(
                children: [
                  _buildAppBar(context),
                  const Spacer(),
                  _buildAlbumCover(screenWidth, image),
                  const Spacer(),
                  _buildSongInfo(),
                  const Spacer(),
                  _buildSlider(sliderValue),
                  _buildTimeLabels(),
                  const Spacer(),
                  _buildControls(),
                  const Spacer(flex: 2),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAppBar(BuildContext context) {
    return Row(
      children: [
        IconButton(
          icon: const Icon(Icons.keyboard_arrow_down, color: Colors.white, size: 30),
          onPressed: () => Navigator.pop(context),
        ),
        Expanded(
          child: Text(
            widget.musicItem.album ?? 'Şimdi Çalıyor',
            textAlign: TextAlign.center,
            style: GoogleFonts.montserrat(fontSize: 16, color: Colors.white70),
          ),
        ),
        const SizedBox(width: 48),
      ],
    );
  }

  Widget _buildAlbumCover(double screenWidth, String image) {
    return Container(
      width: screenWidth * 0.7,
      height: screenWidth * 0.7,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.6),
            spreadRadius: 2,
            blurRadius: 20,
            offset: const Offset(0, 10),
          )
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: image.isNotEmpty
            ? Image.asset(
                image,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => _defaultImagePlaceholder(),
              )
            : _defaultImagePlaceholder(),
      ),
    );
  }

  Widget _defaultImagePlaceholder() {
    return Container(
      color: Colors.grey[800],
      child: const Icon(Icons.music_note, color: Colors.white54, size: 80),
    );
  }

  Widget _buildSongInfo() {
    return Column(
      children: [
        Text(
          widget.musicItem.title,
          style: GoogleFonts.montserrat(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 8),
        Text(
          widget.musicItem.artist,
          style: GoogleFonts.montserrat(fontSize: 16, color: Colors.white70),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  Widget _buildSlider(double value) {
    return SliderTheme(
      data: SliderTheme.of(context).copyWith(
        activeTrackColor: Colors.purpleAccent[100],
        inactiveTrackColor: Colors.grey[700],
        thumbColor: Colors.white,
        overlayColor: Colors.purpleAccent.withAlpha(60),
        thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 7),
        overlayShape: const RoundSliderOverlayShape(overlayRadius: 14),
      ),
      child: Slider(
        value: value,
        min: 0,
        max: 1,
        onChanged: (newValue) {
          final newPosition = Duration(seconds: (newValue * _duration.inSeconds).toInt());
          _seekMusic(newPosition);
        },
      ),
    );
  }

  Widget _buildTimeLabels() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(_formatDuration(_position),
              style: GoogleFonts.montserrat(color: Colors.white70, fontSize: 12)),
          Text(_formatDuration(_duration),
              style: GoogleFonts.montserrat(color: Colors.white70, fontSize: 12)),
        ],
      ),
    );
  }

  Widget _buildControls() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceAround,
      children: [
        IconButton(
          icon: const Icon(Icons.shuffle, color: Colors.white70, size: 28),
          onPressed: () {},
        ),
        IconButton(
          icon: const Icon(Icons.skip_previous, color: Colors.white, size: 40),
          onPressed: () {},
        ),
        Container(
          decoration: BoxDecoration(
            color: Colors.purpleAccent[100],
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: Colors.purpleAccent.shade700.withOpacity(0.5),
                blurRadius: 10,
                spreadRadius: 1,
              ),
            ],
          ),
          child: IconButton(
            icon: Icon(
              _isPlaying ? Icons.pause_circle_filled : Icons.play_circle_filled,
              color: Colors.black,
              size: 60,
            ),
            onPressed: _togglePlayPause,
          ),
        ),
        IconButton(
          icon: const Icon(Icons.skip_next, color: Colors.white, size: 40),
          onPressed: () {},
        ),
        IconButton(
          icon: const Icon(Icons.repeat, color: Colors.white70, size: 28),
          onPressed: () {},
        ),
      ],
    );
  }
}
