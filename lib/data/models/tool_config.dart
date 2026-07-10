import 'package:flutter/material.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';

class ToolConfig {
  final String toolType;
  final String displayName;
  final String description;
  final PhosphorIconData icon;
  final Color accentColor;
  final Color secondaryColor;
  final String cosmicIdentity;
  final String hintText;

  const ToolConfig({
    required this.toolType,
    required this.displayName,
    required this.description,
    required this.icon,
    required this.accentColor,
    required this.secondaryColor,
    required this.cosmicIdentity,
    required this.hintText,
  });
}
