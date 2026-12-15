import 'dart:async';
import 'package:audioplayers/audioplayers.dart';

/// Lightweight pooled audio for combat feedback plus a looping original score.
class KombatAudioManager {
  final AudioPlayer _music = AudioPlayer(playerId: 'kombat_music');
  final List<AudioPlayer> _pool = List.generate(
    6, (i) => AudioPlayer(playerId: 'kombat_sfx_$i'),
  );
  int _cursor = 0;
  bool _disposed = false;
  bool _musicStarted = false;

  Future<void> startMusic({bool menu = false}) async {
    if (_disposed || _musicStarted) return;
    _musicStarted = true;
    await _music.setReleaseMode(ReleaseMode.loop);
    await _music.setVolume(menu ? 0.28 : 0.22);
    await _music.play(AssetSource(
      menu ? 'audio/music/dawn_of_the_ancestors_menu.wav'
           : 'audio/music/ancestral_fire_loop.wav',
    ));
  }

  Future<void> play(String cue, {double volume = 0.8}) async {
    if (_disposed) return;
    final player = _pool[_cursor++ % _pool.length];
    final safeCue = switch (cue) {
      'punch' => 'punch_light',
      'heavy' => 'punch_heavy',
      'kick' => 'kick_impact',
      'block' => 'block_clang',
      'parry' => 'parry_spark',
      'weapon' => 'weapon_clash',
      'whoosh' => 'whoosh_fast',
      'launcher' => 'launcher_burst',
      'special' => 'thunder_special',
      'finisher' => 'finisher_sting',
      'victory' => 'victory_sting',
      'defeat' => 'defeat_sting',
      'confirm' => 'ui_confirm',
      'cancel' => 'ui_cancel',
      _ => 'punch_light',
    };
    await player.stop();
    await player.setVolume(volume.clamp(0.0, 1.0).toDouble());
    await player.play(AssetSource('audio/sfx/$safeCue.wav'));
  }

  Future<void> dispose() async {
    if (_disposed) return;
    _disposed = true;
    await _music.dispose();
    for (final player in _pool) {
      await player.dispose();
    }
  }
}
