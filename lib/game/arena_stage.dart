import 'dart:ui';

import 'package:flame_3d/components.dart';
import 'package:flame_3d/core.dart';
import 'package:flame_3d/game.dart';

/// Stable identifiers for the built-in procedural stages.
enum ArenaId {
  trainingDojo,
  urbanRooftop,
  neonGrid,
  desertCanyon,
  arcticGlacier,
  volcanicCaldera,
  industrialDock,
  bambooForest,
  cyberAlley,
  ancientTemple,
  subwayPlatform,
  skyBridge,
  graveyardCourtyard,
}

/// Owns every 3D node and light mounted for one arena. Stage geometry is
/// built before it is attached to the world so partial mounts can be cleaned.
abstract class ArenaStage {
  final List<Component3D> _nodes = <Component3D>[];
  final List<LightComponent> _lights = <LightComponent>[];
  World3D? _world;
  bool _mounted = false;

  ArenaId get id;
  String get displayName;
  bool get isMounted => _mounted;

  Future<void> onMount(World3D world);

  void trackNode(World3D world, Component3D node) {
    _nodes.add(node);
  }

  void trackLight(World3D world, LightComponent light) {
    _lights.add(light);
  }

  Future<void> mount(World3D world) async {
    if (_mounted) return;
    _world = world;
    try {
      await onMount(world);
      for (final node in _nodes) {
        await world.add(node);
      }
      for (final light in _lights) {
        await world.add(light);
      }
      _mounted = true;
    } catch (_) {
      await dispose();
      rethrow;
    }
  }

  Future<void> dispose() async {
    final mountedComponents = <Component3D>[..._nodes, ..._lights];
    for (final component in mountedComponents) {
      if (component.isMounted) component.removeFromParent();
    }
    await Future.wait(
      mountedComponents
          .where((component) => component.isMounted)
          .map((component) => component.removed),
    );
    _nodes.clear();
    _lights.clear();
    _world = null;
    _mounted = false;
  }
}
