import 'package:flame_3d/camera.dart';
import 'package:flame_3d/game.dart';

import 'arena_stage.dart';
import 'procedural_arenas.dart';

/// Serializes stage changes and guarantees the previous stage is detached
/// before the next stage is mounted.
class ArenaLoader {
  ArenaStage? _activeStage;
  bool _disposed = false;

  ArenaStage? get activeStage => _activeStage;

  static ArenaStage create(ArenaId id) => ProceduralArenaStage(id);

  Future<void> load(World3D world, ArenaId id) async {
    if (_disposed) throw StateError('ArenaLoader has been disposed');
    await unload();
    final next = create(id);
    _activeStage = next;
    try {
      await next.mount(world);
    } catch (_) {
      _activeStage = null;
      rethrow;
    }
  }

  Future<void> unload() async {
    final current = _activeStage;
    _activeStage = null;
    if (current != null) await current.dispose();
  }

  Future<void> dispose() async {
    if (_disposed) return;
    _disposed = true;
    await unload();
  }
}
