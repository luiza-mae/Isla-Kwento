import 'package:flutter/material.dart';

class PictureGameConfig {
  final String missionId;
  final String gameName;
  final String backgroundAsset;
  final String targetAsset;
  final List<String> draggableAssets;
  final String instructionObjectName;
  final List<Alignment> targetSlots;

  const PictureGameConfig({
    required this.missionId,
    required this.gameName,
    required this.backgroundAsset,
    required this.targetAsset,
    required this.draggableAssets,
    required this.instructionObjectName,
    required this.targetSlots,
  });
}
