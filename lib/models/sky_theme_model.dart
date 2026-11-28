import 'package:flutter/material.dart';

enum SkySceneStyle { classic, natural, neonCity }

class SkyThemeModel {
  final String id;
  final String name;
  final int cost;
  final Color topColor;
  final Color bottomColor;
  final Color cloudColor;
  final Color gateStartColor;
  final Color gateEndColor;
  final SkySceneStyle sceneStyle;

  const SkyThemeModel({
    required this.id,
    required this.name,
    required this.cost,
    required this.topColor,
    required this.bottomColor,
    required this.cloudColor,
    required this.gateStartColor,
    required this.gateEndColor,
    this.sceneStyle = SkySceneStyle.classic,
  });

  static const List<SkyThemeModel> all = [
    SkyThemeModel(
      id: 'blue_sky',
      name: 'Blue Sky',
      cost: 0,
      topColor: Color(0xFF1E3C72),
      bottomColor: Color(0xFF2A5298),
      cloudColor: Color(0xFFFFFFFF),
      gateStartColor: Color(0xFF00C6FF),
      gateEndColor: Color(0xFF0072FF),
    ),
    SkyThemeModel(
      id: 'sunset',
      name: 'Sunset',
      cost: 150,
      topColor: Color(0xFF42205F),
      bottomColor: Color(0xFFF08A4B),
      cloudColor: Color(0xFFFFD7B5),
      gateStartColor: Color(0xFFFFD166),
      gateEndColor: Color(0xFFFF6B35),
    ),
    SkyThemeModel(
      id: 'aurora',
      name: 'Aurora',
      cost: 300,
      topColor: Color(0xFF062E45),
      bottomColor: Color(0xFF159D9C),
      cloudColor: Color(0xFFA8FFF0),
      gateStartColor: Color(0xFF64FFDA),
      gateEndColor: Color(0xFF00B8D4),
    ),
    SkyThemeModel(
      id: 'cosmic',
      name: 'Cosmic',
      cost: 500,
      topColor: Color(0xFF10002B),
      bottomColor: Color(0xFF5A189A),
      cloudColor: Color(0xFFE0AAFF),
      gateStartColor: Color(0xFFE040FB),
      gateEndColor: Color(0xFF9C27B0),
    ),
    SkyThemeModel(
      id: 'natural',
      name: 'Natural',
      cost: 0,
      topColor: Color(0xFF14BCEB),
      bottomColor: Color(0xFF17D2D5),
      cloudColor: Color(0xFFF5FFF3),
      gateStartColor: Color(0xFF7ED13B),
      gateEndColor: Color(0xFF4D9F27),
      sceneStyle: SkySceneStyle.natural,
    ),
    SkyThemeModel(
      id: 'neon_city',
      name: 'Neon City',
      cost: 150,
      topColor: Color(0xFF10051F),
      bottomColor: Color(0xFF351144),
      cloudColor: Color(0xFFFB64EE),
      gateStartColor: Color(0xFF31F4FF),
      gateEndColor: Color(0xFFFF3BD4),
      sceneStyle: SkySceneStyle.neonCity,
    ),
  ];

  static SkyThemeModel byId(String id) =>
      all.firstWhere((theme) => theme.id == id, orElse: () => all.first);
}
