import 'dart:ui';

import 'package:flame_3d/components.dart';
import 'package:flame_3d/core.dart';
import 'package:flame_3d/game.dart';
import 'package:flame_3d/model.dart';
import 'package:flame_3d/resources.dart';
import 'package:flame_3d/parser.dart';

import '../../models/arena_data.dart';

/// Procedural 3D fighting stage. All dimensions are in world units.
class ArenaComponent extends Component3D {
  final ArenaData arena;
  ArenaComponent({required this.arena});

  @override
  Future<void> onLoad() async {
    await _buildStage();
  }

  SpatialMaterial _material(int color) => SpatialMaterial(
    albedoTexture: ColorTexture(Color(color)),
  );

  void _box(Vector3 position, Vector3 size, int color) {
    add(MeshComponent(
      position: position,
      mesh: CuboidMesh(size: size, material: _material(color)),
    ));
  }

  Future<void> _buildStage() async {
    // Procedural stages are mounted by ArenaLoader; this component remains as
    // the arena metadata/hazard anchor without drawing a duplicate base stage.
    if (arena.environment.startsWith('procedural_')) return;
    final stone = arena.palette;
    const darkStone = 0xFF29232B;
    const trim = 0xFFE2B66D;
    const shadow = 0xFF17151B;

    // Main combat floor, raised plinth and a contrasting center lane.
    _box(Vector3(0, -0.35, 0), Vector3(22, 0.7, 9), darkStone);
    _box(Vector3(0, 0.02, 0), Vector3(19.5, 0.08, 7.8), stone);
    _box(Vector3(0, 0.075, 0), Vector3(0.12, 0.035, 7.4), trim);
    for (final x in [-8.8, 8.8]) {
      _box(Vector3(x, 0.08, 0), Vector3(0.08, 0.04, 7.3), trim);
    }

    // Architectural backdrop and side pylons frame the playable space.
    _box(Vector3(0, 3.1, -5.8), Vector3(22, 6.2, 0.5), shadow);
    for (final x in [-9.2, -6.1, 6.1, 9.2]) {
      _box(Vector3(x, 2.0, -3.7), Vector3(0.85, 4.0, 0.9), stone);
      _box(Vector3(x, 4.1, -3.7), Vector3(1.2, 0.25, 1.2), trim);
      _box(Vector3(x, 0.35, -3.7), Vector3(1.1, 0.35, 1.1), darkStone);
    }

    // Elevated side structures give each stage a strong silhouette.
    _box(Vector3(-10.1, 1.3, 0), Vector3(0.5, 2.6, 8), darkStone);
    _box(Vector3(10.1, 1.3, 0), Vector3(0.5, 2.6, 8), darkStone);

    if (arena.environment == 'desert_temple') {
      final temple = await ModelParser.parse('assets/models/arena/egyptian_temple.glb');
      await add(ModelComponent(
        model: temple,
        position: Vector3(0, 0, -7.4),
        scale: Vector3.all(3.2),
      ));
    }

    // Stage-specific landmark silhouettes and imported cultural set dressing.
    switch (arena.environment) {
      case 'storm_cliffs':
        for (final x in [-7.5, 7.5]) {
          _box(Vector3(x, 4.8, -5.0), Vector3(0.35, 5.0, 0.35), 0xFF6E8FCB);
        }
        break;
      case 'baobab_grove':
        await _addBackdropModel('assets/models/arena/low_poly_baobab.glb', Vector3(-7.5, 0, -5.2), 2.4);
        await _addBackdropModel('assets/models/arena/low_poly_baobab.glb', Vector3(7.5, 0, -5.2), 2.4);
        await _addBackdropModel('assets/models/arena/african_round_hut.glb', Vector3(0, 0, -8.0), 2.0);
        break;
      case 'rift_valley':
        await _addBackdropModel('assets/models/arena/low_poly_acacia.glb', Vector3(-7.8, 0, -5.4), 2.5);
        await _addBackdropModel('assets/models/arena/low_poly_acacia.glb', Vector3(7.8, 0, -5.4), 2.5);
        for (final x in [-8.0, 8.0]) {
          _box(Vector3(x, 2.2, -5.3), Vector3(2.4, 4.4, 1.5), 0xFF744333);
        }
        break;
      case 'savanna_courtyard':
        await _addBackdropModel('assets/models/arena/african_round_hut.glb', Vector3(-7.0, 0, -7.0), 1.7);
        await _addBackdropModel('assets/models/arena/african_round_hut.glb', Vector3(7.0, 0, -7.0), 1.7);
        _box(Vector3(0, 2.5, -5.1), Vector3(4.5, 5.0, 0.45), 0xFF6C452D);
        break;
      case 'desert_temple':
        break;
    }
  }

  Future<void> _addBackdropModel(String asset, Vector3 position, double scale) async {
    final model = await ModelParser.parse(asset);
    await add(ModelComponent(
      model: model,
      position: position,
      scale: Vector3.all(scale),
    ));
  }
}
