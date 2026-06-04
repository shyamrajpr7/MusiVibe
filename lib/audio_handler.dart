/// MusiVibe - Audio Service Handler
/// Manages background audio playback with lock screen controls
/// Resolves YouTube video IDs to real stream URLs at play time

import 'package:audio_service/audio_service.dart';
import 'package:just_audio/just_audio.dart';
import 'package:youtube_explode_dart/youtube_explode_dart.dart';
import 'models/song_model.dart';

class MusiVibeAudioHandler extends BaseAudioHandler
    with QueueHandler, SeekHandler {
  final AudioPlayer _player = AudioPlayer();
  final YoutubeExplode _yt = YoutubeExplode();

  final List<Song> _queue = [];
  int _currentIndex = 0;

  MusiVibeAudioHandler() {
    _init();
  }

  void _init() {
    _player.playbackEventStream.listen((event) {
      _broadcastState();
    });

    _player.currentIndexStream.listen((index) {
      if (index != null && index < _queue.length) {
        _currentIndex = index;
        mediaItem.add(_queue[index].toMediaItem());
      }
    });

    _player.durationStream.listen((duration) {
      if (duration != null) {
        final current = mediaItem.value;
        if (current != null) {
          mediaItem.add(current.copyWith(duration: duration));
        }
      }
    });

    _player.processingStateStream.listen((state) {
      if (state == ProcessingState.completed) {
        skipToNext();
      }
    });
  }

  // =========================================================================
  // STREAM URL RESOLUTION
  // =========================================================================

  /// Resolve a YouTube video ID to a direct audio stream URL
  Future<String> _resolveStreamUrl(String videoId) async {
    try {
      print('🎵 Resolving stream for: $videoId'); // ADD THIS
      final manifest = await _yt.videos.streamsClient.getManifest(videoId);
      final audioStreams = manifest.audioOnly.sortByBitrate();
      if (audioStreams.isNotEmpty) {
        final url = audioStreams.last.url.toString();
        print(' Stream URL found: $url'); // ADD THIS
        return url;
      }
    } catch (e) {
      print(' Stream resolve error: $e'); // ADD THIS
    }
    return '';
  }

  // =========================================================================
  // PLAYBACK CONTROLS
  // =========================================================================

  @override
  Future<void> play() async {
    await _player.play();
    _broadcastState();
  }

  @override
  Future<void> pause() async {
    await _player.pause();
    _broadcastState();
  }

  @override
  Future<void> stop() async {
    await _player.stop();
    await super.stop();
  }

  @override
  Future<void> seek(Duration position) async {
    await _player.seek(position);
  }

  @override
  Future<void> skipToNext() async {
    if (_currentIndex < _queue.length - 1) {
      _currentIndex++;
      await _playSongAtIndex(_currentIndex);
    }
  }

  @override
  Future<void> skipToPrevious() async {
    if (_currentIndex > 0) {
      _currentIndex--;
      await _playSongAtIndex(_currentIndex);
    }
  }

  @override
  Future<void> skipToQueueItem(int index) async {
    if (index >= 0 && index < _queue.length) {
      _currentIndex = index;
      await _playSongAtIndex(index);
    }
  }

  // =========================================================================
  // QUEUE MANAGEMENT
  // =========================================================================

  Future<void> setQueue(List<Song> songs, {int startIndex = 0}) async {
    _queue.clear();
    _queue.addAll(songs);
    _currentIndex = startIndex;
    queue.add(_queue.map((song) => song.toMediaItem()).toList());
    if (songs.isNotEmpty) {
      await _playSongAtIndex(startIndex);
    }
  }

  Future<void> addToQueue(Song song) async {
    _queue.add(song);
    queue.add(_queue.map((song) => song.toMediaItem()).toList());
  }

  Future<void> removeFromQueue(int index) async {
    if (index >= 0 && index < _queue.length) {
      _queue.removeAt(index);
      queue.add(_queue.map((song) => song.toMediaItem()).toList());
      if (index == _currentIndex) {
        await skipToNext();
      } else if (index < _currentIndex) {
        _currentIndex--;
      }
    }
  }

  // =========================================================================
  // SHUFFLE & REPEAT
  // =========================================================================

  @override
  Future<void> setShuffleMode(AudioServiceShuffleMode shuffleMode) async {
    final enabled = shuffleMode == AudioServiceShuffleMode.all;
    if (enabled) await _player.shuffle();
    await _player.setShuffleModeEnabled(enabled);
    playbackState.add(playbackState.value.copyWith(shuffleMode: shuffleMode));
  }

  Future<void> setRepeatMode(AudioServiceRepeatMode mode) async {
    switch (mode) {
      case AudioServiceRepeatMode.none:
        await _player.setLoopMode(LoopMode.off);
        break;
      case AudioServiceRepeatMode.one:
        await _player.setLoopMode(LoopMode.one);
        break;
      case AudioServiceRepeatMode.all:
        await _player.setLoopMode(LoopMode.all);
        break;
      default:
        await _player.setLoopMode(LoopMode.off);
    }
    _broadcastState();
  }

  // =========================================================================
  // PRIVATE HELPERS
  // =========================================================================

  Future<void> _playSongAtIndex(int index) async {
    if (index >= 0 && index < _queue.length) {
      final song = _queue[index];
      try {
        // song.streamUrl holds the YouTube video ID
        // Resolve to actual audio stream URL first
        final streamUrl = await _resolveStreamUrl(song.streamUrl);

        if (streamUrl.isEmpty) {
          print('Could not resolve stream for ${song.title}, skipping...');
          if (index < _queue.length - 1) await skipToNext();
          return;
        }

        await _player.setUrl(streamUrl);
        mediaItem.add(song.toMediaItem());
        await _player.play();
        _broadcastState();
      } catch (e) {
        print('Error playing song: $e');
        if (index < _queue.length - 1) await skipToNext();
      }
    }
  }

  void _broadcastState() {
    playbackState.add(PlaybackState(
      controls: [
        MediaControl.skipToPrevious,
        _player.playing ? MediaControl.pause : MediaControl.play,
        MediaControl.skipToNext,
      ],
      systemActions: {
        MediaAction.seek,
        MediaAction.seekForward,
        MediaAction.seekBackward,
      },
      androidCompactActionIndices: const [0, 1, 2],
      processingState: _getProcessingState(),
      playing: _player.playing,
      updatePosition: _player.position,
      bufferedPosition: _player.bufferedPosition,
      speed: _player.speed,
      queueIndex: _currentIndex,
    ));
  }

  AudioProcessingState _getProcessingState() {
    switch (_player.processingState) {
      case ProcessingState.idle:
        return AudioProcessingState.idle;
      case ProcessingState.loading:
        return AudioProcessingState.loading;
      case ProcessingState.buffering:
        return AudioProcessingState.buffering;
      case ProcessingState.ready:
        return AudioProcessingState.ready;
      case ProcessingState.completed:
        return AudioProcessingState.completed;
      default:
        return AudioProcessingState.idle;
    }
  }

  // =========================================================================
  // GETTERS
  // =========================================================================

  Stream<Duration> get positionStream => _player.positionStream;
  Stream<Duration?> get durationStream => _player.durationStream;
  Stream<bool> get playingStream => _player.playingStream;
  Song? get currentSong => _queue.isNotEmpty ? _queue[_currentIndex] : null;
  List<Song> get currentQueue => List.unmodifiable(_queue);

  // =========================================================================
  // CLEANUP
  // =========================================================================

  @override
  Future<void> customAction(String name, [Map<String, dynamic>? extras]) async {
    if (name == 'dispose') {
      _yt.close();
      await _player.dispose();
    }
  }
}

// Extension to convert Song to MediaItem
extension SongToMediaItem on Song {
  MediaItem toMediaItem() {
    return MediaItem(
      id: id,
      title: title,
      artist: artist,
      album: album ?? 'Unknown Album',
      duration: duration,
      artUri: Uri.tryParse(thumbnailUrl),
      genre: genre,
      extras: {
        'streamUrl': streamUrl,
        'releaseYear': releaseYear,
      },
    );
  }
}

// Singleton instance
MusiVibeAudioHandler? _audioHandler;

Future<MusiVibeAudioHandler> getAudioHandler() async {
  if (_audioHandler != null) return _audioHandler!;

  _audioHandler = await AudioService.init(
    builder: () => MusiVibeAudioHandler(),
    config: const AudioServiceConfig(
      androidNotificationChannelId: 'com.musivibe.app.channel.audio',
      androidNotificationChannelName: 'MusiVibe Playback',
      androidNotificationOngoing: true,
      androidStopForegroundOnPause: true,
      androidNotificationIcon: 'mipmap/ic_launcher',
      fastForwardInterval: Duration(seconds: 10),
      rewindInterval: Duration(seconds: 10),
    ),
  );

  return _audioHandler!;
}
