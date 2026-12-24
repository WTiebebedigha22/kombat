import 'dart:ui';

import 'package:flame_3d/camera.dart';
import 'package:flame_3d/components.dart';
import 'package:flame_3d/core.dart';
import 'package:flame_3d/game.dart';
import 'package:flame_3d/resources.dart';

import 'arena_stage.dart';

class _Prop {
  _Prop(this.position, this.size, this.color);
  final Vector3 position;
  final Vector3 size;
  final Color color;
}

class _StageStyle {
  _StageStyle({
    required this.floor,
    required this.keyColor,
    required this.ambientColor,
    required this.keyPosition,
    required this.props,
    Vector3? floorSize,
  }) : floorSize = floorSize ?? Vector3(18, .5, 11);
  final Color floor, keyColor, ambientColor;
  final Vector3 keyPosition, floorSize;
  final List<_Prop> props;
  final double keyIntensity = 1.2;
  final double ambientIntensity = .5;
}

final _styles = <ArenaId, _StageStyle>{
  ArenaId.trainingDojo: _StageStyle(
    floor: Color(0xFF72513A), keyColor: Color(0xFFFFE0B2),
    ambientColor: Color(0xFF4B3628), keyPosition: Vector3(4, 12, 7),
    props: [
      _Prop(Vector3(0, 2, -6), Vector3(18, 4, .45), Color(0xFF3B2922)),
      _Prop(Vector3(-7, 1.5, -5.3), Vector3(.7, 3, .7), Color(0xFFB77945)),
      _Prop(Vector3(7, 1.5, -5.3), Vector3(.7, 3, .7), Color(0xFFB77945)),
    ],
  ),
  ArenaId.urbanRooftop: _StageStyle(
    floor: Color(0xFF454B55), keyColor: Color(0xFFFFD7A1),
    ambientColor: Color(0xFF26344A), keyPosition: Vector3(8, 13, 5),
    props: [
      _Prop(Vector3(0, 2, -6), Vector3(18, 4, .5), Color(0xFF252B35)),
      _Prop(Vector3(-7, 1.2, -4.8), Vector3(2, 2.4, 1.8), Color(0xFF68717E)),
      _Prop(Vector3(7, 1.2, -4.8), Vector3(2, 2.4, 1.8), Color(0xFF68717E)),
    ],
  ),
  ArenaId.neonGrid: _StageStyle(
    floor: Color(0xFF15152A), keyColor: Color(0xFF00E5FF),
    ambientColor: Color(0xFF3A145F), keyPosition: Vector3(-5, 11, 7),
    props: [
      _Prop(Vector3(0, 2.2, -5.8), Vector3(18, 4.4, .25), Color(0xFF28204A)),
      _Prop(Vector3(-5, 1.5, -4.9), Vector3(3, 3, .12), Color(0xFFFF2D95)),
      _Prop(Vector3(5, 1.5, -4.9), Vector3(3, 3, .12), Color(0xFF00E5FF)),
    ],
  ),
  ArenaId.desertCanyon: _StageStyle(
    floor: Color(0xFFD69F6A), keyColor: Color(0xFFFFD29D),
    ambientColor: Color(0xFF6B4423), keyPosition: Vector3(10, 14, 6),
    props: [
      _Prop(Vector3(-6.5, 1.6, -6.5), Vector3(5, 3.2, 2.5), Color(0xFFA0522D)),
      _Prop(Vector3(5.8, 1.2, -6.8), Vector3(6.2, 2.4, 2.8), Color(0xFFA0522D)),
      _Prop(Vector3(.5, 2.25, -7.2), Vector3(3, 4.5, 2), Color(0xFF8B451F)),
    ],
  ),
  ArenaId.arcticGlacier: _StageStyle(
    floor: Color(0xFFCDE9F6), keyColor: Color(0xFFD8F3FF),
    ambientColor: Color(0xFF4A6FA5), keyPosition: Vector3(-6, 12, 8),
    props: [
      _Prop(Vector3(-7, 2.4, -5.8), Vector3(1.4, 4.8, 1.3), Color(0xFF7EC8E3)),
      _Prop(Vector3(-2.8, 1.6, -6.2), Vector3(1.8, 3.2, 1.3), Color(0xFF7EC8E3)),
      _Prop(Vector3(3.2, 2.1, -6), Vector3(1.6, 4.2, 1.3), Color(0xFF7EC8E3)),
      _Prop(Vector3(7.2, 2.8, -5.7), Vector3(1.5, 5.6, 1.3), Color(0xFF7EC8E3)),
    ],
  ),
  ArenaId.volcanicCaldera: _StageStyle(
    floor: Color(0xFF232022), keyColor: Color(0xFFFF7B39),
    ambientColor: Color(0xFF3A1610), keyPosition: Vector3(0, 10, 6),
    props: [
      _Prop(Vector3(0, -.18, -5.3), Vector3(18, .12, .6), Color(0xFFFF4500)),
      _Prop(Vector3(0, -.18, 5.3), Vector3(18, .12, .6), Color(0xFFFF4500)),
      _Prop(Vector3(-6.8, 1.9, -6.6), Vector3(1.8, 3.8, 1.4), Color(0xFF181416)),
      _Prop(Vector3(0, 1.9, -6.6), Vector3(1.8, 3.8, 1.4), Color(0xFF181416)),
      _Prop(Vector3(6.8, 1.9, -6.6), Vector3(1.8, 3.8, 1.4), Color(0xFF181416)),
    ],
  ),
  ArenaId.industrialDock: _StageStyle(
    floor: Color(0xFF474E57), keyColor: Color(0xFFFFC168),
    ambientColor: Color(0xFF2B323A), keyPosition: Vector3(8, 11, 7),
    props: [
      _Prop(Vector3(-5.2, 1.2, -5.8), Vector3(4.8, 2.4, 2.2), Color(0xFF9B2C2C)),
      _Prop(Vector3(4.8, 1.2, -5.8), Vector3(4.8, 2.4, 2.2), Color(0xFF2B6CB0)),
      _Prop(Vector3(4.8, 3.6, -5.8), Vector3(4.8, 2.4, 2.2), Color(0xFFD69E2E)),
    ],
  ),
  ArenaId.bambooForest: _StageStyle(
    floor: Color(0xFF3B5A37), keyColor: Color(0xFFD9F99D),
    ambientColor: Color(0xFF28422B), keyPosition: Vector3(5, 14, 6),
    props: [
      _Prop(Vector3(0, .03, 0), Vector3(10, .06, 5.5), Color(0xFF8E9189)),
      for (final x in [-7, -5, -3, -1, 1, 3, 5, 7])
        _Prop(Vector3(x.toDouble(), 3.1, -5.2), Vector3(.32, 6.2, .32), Color(0xFF6B8E23)),
    ],
  ),
  ArenaId.cyberAlley: _StageStyle(
    floor: Color(0xFF1B1E26), keyColor: Color(0xFFFF4FD8),
    ambientColor: Color(0xFF1A142B), keyPosition: Vector3(-6, 10, 8),
    props: [
      _Prop(Vector3(0, 3, -5.3), Vector3(18, 6, .6), Color(0xFF252333)),
      _Prop(Vector3(-4.2, 3.4, -4.95), Vector3(3.6, 1.1, .12), Color(0xFFFF2A85)),
      _Prop(Vector3(4, 2.8, -4.95), Vector3(3.2, .9, .12), Color(0xFF00F0FF)),
    ],
  ),
  ArenaId.ancientTemple: _StageStyle(
    floor: Color(0xFFC2B280), keyColor: Color(0xFFFFE9B0),
    ambientColor: Color(0xFF5A4E3B), keyPosition: Vector3(9, 13, 7),
    props: [
      _Prop(Vector3(0, .35, -4.6), Vector3(8, .7, 2), Color(0xFFA8986A)),
      _Prop(Vector3(-6.5, 2.6, -4.6), Vector3(.85, 5.2, .85), Color(0xFF8D8060)),
      _Prop(Vector3(-3.5, 1.4, -4.6), Vector3(.85, 2.8, .85), Color(0xFF8D8060)),
      _Prop(Vector3(3.5, 2, -4.6), Vector3(.85, 4, .85), Color(0xFF8D8060)),
      _Prop(Vector3(6.5, 2.8, -4.6), Vector3(.85, 5.6, .85), Color(0xFF8D8060)),
    ],
  ),
  ArenaId.subwayPlatform: _StageStyle(
    floor: Color(0xFF64748B), keyColor: Color(0xFFF1F5F9),
    ambientColor: Color(0xFF334155), keyPosition: Vector3(0, 8, 6),
    floorSize: Vector3(20, .5, 10),
    props: [
      _Prop(Vector3(0, .02, -4.4), Vector3(20, .04, .45), Color(0xFFFACC15)),
      _Prop(Vector3(-6, 2.6, -3.5), Vector3(.65, 5.2, .65), Color(0xFF1E293B)),
      _Prop(Vector3(0, 2.6, -3.5), Vector3(.65, 5.2, .65), Color(0xFF1E293B)),
      _Prop(Vector3(6, 2.6, -3.5), Vector3(.65, 5.2, .65), Color(0xFF1E293B)),
    ],
  ),
  ArenaId.skyBridge: _StageStyle(
    floor: Color(0xFFCBD5E1), keyColor: Color(0xFFFFFFFF),
    ambientColor: Color(0xFF60A5FA), keyPosition: Vector3(-10, 15, 8),
    floorSize: Vector3(22, .45, 8),
    props: [
      _Prop(Vector3(0, .55, -3.9), Vector3(22, .3, .2), Color(0xFF0F172A)),
      _Prop(Vector3(0, .55, 3.9), Vector3(22, .3, .2), Color(0xFF0F172A)),
      _Prop(Vector3(-8, 3.75, -4.4), Vector3(.9, 7.5, .9), Color(0xFFE2E8F0)),
      _Prop(Vector3(8, 3.75, -4.4), Vector3(.9, 7.5, .9), Color(0xFFE2E8F0)),
    ],
  ),
  ArenaId.graveyardCourtyard: _StageStyle(
    floor: Color(0xFF2B2F2B), keyColor: Color(0xFFB8C9E8),
    ambientColor: Color(0xFF1F2937), keyPosition: Vector3(4, 12, 8),
    props: [
      for (final x in [-8.0, -6.0, -4.0, -2.0, 0.0, 2.0, 4.0, 6.0, 8.0])
        _Prop(Vector3(x, 1.4, -5.2), Vector3(.22, 2.8, .22), Color(0xFF111315)),
      _Prop(Vector3(-5.2, .7, -4.2), Vector3(.8, 1.4, .25), Color(0xFF6B7280)),
      _Prop(Vector3(-1.8, .55, -4.5), Vector3(.8, 1.1, .25), Color(0xFF6B7280)),
      _Prop(Vector3(2.4, .8, -4.1), Vector3(.8, 1.6, .25), Color(0xFF6B7280)),
      _Prop(Vector3(5.8, .6, -4.4), Vector3(.8, 1.2, .25), Color(0xFF6B7280)),
    ],
  ),
};

class ProceduralArenaStage extends ArenaStage {
  ProceduralArenaStage(this.id);
  @override
  final ArenaId id;
  @override
  String get displayName => switch (id) {
    ArenaId.trainingDojo => 'Training Dojo',
    ArenaId.urbanRooftop => 'Urban Rooftop',
    ArenaId.neonGrid => 'Neon Grid',
    ArenaId.desertCanyon => 'Desert Canyon',
    ArenaId.arcticGlacier => 'Arctic Glacier',
    ArenaId.volcanicCaldera => 'Volcanic Caldera',
    ArenaId.industrialDock => 'Industrial Dock',
    ArenaId.bambooForest => 'Bamboo Forest',
    ArenaId.cyberAlley => 'Cyber Alley',
    ArenaId.ancientTemple => 'Ancient Temple',
    ArenaId.subwayPlatform => 'Subway Platform',
    ArenaId.skyBridge => 'Sky Bridge',
    ArenaId.graveyardCourtyard => 'Graveyard Courtyard',
  };

  @override
  Future<void> onMount(World3D world) async {
    final style = _styles[id]!;
    trackLight(world, LightComponent.point(
      position: style.keyPosition,
      color: style.keyColor,
      intensity: style.keyIntensity,
    ));
    trackLight(world, LightComponent.ambient(
      color: style.ambientColor,
      intensity: style.ambientIntensity,
    ));
    trackNode(world, MeshComponent(
      position: Vector3(0, -style.floorSize.y / 2, 0),
      mesh: CuboidMesh(
        size: style.floorSize,
        material: SpatialMaterial(albedoColor: style.floor),
      ),
    ));
    for (final prop in style.props) {
      trackNode(world, MeshComponent(
        position: prop.position,
        mesh: CuboidMesh(
          size: prop.size,
          material: SpatialMaterial(albedoColor: prop.color),
        ),
      ));
    }
  }
}
