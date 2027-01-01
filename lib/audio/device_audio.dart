import 'dart:async';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import 'game_audio.dart';

/// Plays sound on the device. If audio fails, the game carries on silently.
class DeviceAudio extends GameAudio with WidgetsBindingObserver {
  DeviceAudio() {
    WidgetsBinding.instance.addObserver(this);
    unawaited(_quietly(_prepare));
  }

  static const _voices = 8;
  static const _fadeSteps = 10;

  final _effects = [for (var i = 0; i < _voices; i++) AudioPlayer()];
  final _musicPlayer = AudioPlayer();
  var _next = 0;
  Music? _wanted;
  Music? _playing;
  var _changing = false;

  /// Part of the usual volume of the music.
  var _level = 1.0;

  /// Browsers block audio until the first tap. Music started too early hangs,
  /// so on the web we wait for the sound of that first tap.
  var _unlocked = !kIsWeb;

  Future<void> _prepare() async {
    // Stay quiet in silent mode, and do not interrupt music from other apps.
    await AudioPlayer.global.setAudioContext(
      AudioContextConfig(
        respectSilence: true,
        focus: AudioContextConfigFocus.mixWithOthers,
      ).build(),
    );
    await _musicPlayer.setReleaseMode(ReleaseMode.loop);
    for (final player in _effects) {
      await player.setReleaseMode(ReleaseMode.stop);
    }
  }

  @override
  void play(Sfx sound) {
    _unlocked = true;
    if (muted.value) return;
    final player = _effects[_next];
    _next = (_next + 1) % _voices;
    unawaited(
      _quietly(
        () => player.play(
          AssetSource('sounds/${sound.file}.mp3'),
          volume: sound.volume,
        ),
      ),
    );
    // Music starts here on the first tap, or if an earlier attempt failed.
    if (_playing != _wanted) unawaited(_change());
  }

  @override
  void music(Music? track) {
    _wanted = track;
    unawaited(_change());
  }

  @override
  void lowerMusic({required bool low}) {
    _level = low ? .3 : 1;
    if (_playing case final track? when !_changing) {
      unawaited(_quietly(() => _musicPlayer.setVolume(track.volume * _level)));
    }
  }

  @override
  void toggleMute() {
    _unlocked = true;
    super.toggleMute();
    if (muted.value) {
      for (final player in _effects) {
        unawaited(_quietly(player.stop));
      }
    }
    unawaited(_change());
  }

  Future<void> _change() async {
    if (_changing || !_unlocked) return;
    _changing = true;
    try {
      while (true) {
        final target = muted.value ? null : _wanted;
        if (target == _playing) return;
        if (_playing case final old?) {
          for (var i = _fadeSteps - 1; i >= 0; i--) {
            await _musicPlayer.setVolume(old.volume * _level * i / _fadeSteps);
            await Future<void>.delayed(const Duration(milliseconds: 35));
          }
          await _musicPlayer.stop();
          _playing = null;
          continue;
        }
        await _musicPlayer
            .play(
              AssetSource('sounds/${target!.file}.mp3'),
              volume: target.volume * _level,
            )
            .timeout(const Duration(seconds: 5));
        _playing = target;
      }
    } on Object catch (error) {
      debugPrint('Could not play music: $error');
      _playing = null;
    } finally {
      _changing = false;
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (_playing == null) return;
    if (state == AppLifecycleState.resumed) {
      unawaited(_quietly(_musicPlayer.resume));
    } else if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.hidden) {
      unawaited(_quietly(_musicPlayer.pause));
    }
  }

  Future<void> _quietly(Future<void> Function() action) async {
    try {
      await action();
    } on Object catch (error) {
      debugPrint('Could not play sound: $error');
    }
  }
}
