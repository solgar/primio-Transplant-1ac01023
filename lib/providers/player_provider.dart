import 'dart:async';
import 'package:flutter/foundation.dart';
import '../models/track.dart';
import '../services/music_service.dart';

class PlayerProvider extends ChangeNotifier {
  final MusicService _service;
  PlayerProvider({required MusicService service}) : _service = service;

  Track? _currentTrack;
  Track? get currentTrack => _currentTrack;

  List<Track> _queue = [];
  List<Track> get queue => _queue;

  bool _isPlaying = false;
  bool get isPlaying => _isPlaying;

  Duration _position = Duration.zero;
  Duration get position => _position;

  bool _shuffle = false;
  bool get shuffle => _shuffle;

  bool _repeat = false;
  bool get repeat => _repeat;

  Timer? _timer;

  void playTrack(Track track, {List<Track>? queue}) {
    _currentTrack = track;
    _isPlaying = true;
    _position = Duration.zero;
    if (queue != null) _queue = queue;
    _startTimer();
    notifyListeners();
  }

  void playAlbum(String albumId) {
    final tracks = _service.getTracksByAlbum(albumId);
    if (tracks.isNotEmpty) {
      _queue = tracks;
      playTrack(tracks.first, queue: tracks);
    }
  }

  void togglePlayPause() {
    _isPlaying = !_isPlaying;
    if (_isPlaying) {
      _startTimer();
    } else {
      _timer?.cancel();
    }
    notifyListeners();
  }

  void seek(Duration position) {
    _position = position;
    notifyListeners();
  }

  void skipNext() {
    if (_queue.isEmpty || _currentTrack == null) return;
    final idx = _queue.indexWhere((t) => t.id == _currentTrack!.id);
    if (idx < _queue.length - 1) {
      playTrack(_queue[idx + 1]);
    } else if (_repeat) {
      playTrack(_queue.first);
    }
  }

  void skipPrevious() {
    if (_queue.isEmpty || _currentTrack == null) return;
    if (_position.inSeconds > 3) {
      _position = Duration.zero;
      notifyListeners();
      return;
    }
    final idx = _queue.indexWhere((t) => t.id == _currentTrack!.id);
    if (idx > 0) {
      playTrack(_queue[idx - 1]);
    }
  }

  void toggleShuffle() {
    _shuffle = !_shuffle;
    notifyListeners();
  }

  void toggleRepeat() {
    _repeat = !_repeat;
    notifyListeners();
  }

  void _startTimer() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (_currentTrack != null && _position < _currentTrack!.duration) {
        _position += const Duration(seconds: 1);
        notifyListeners();
      } else if (_currentTrack != null) {
        skipNext();
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
}
