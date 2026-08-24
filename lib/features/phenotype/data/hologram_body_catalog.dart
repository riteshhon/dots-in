import 'dart:convert';

import 'package:flutter/services.dart';

import '../../../core/constants/app_assets.dart';

/// Anatomical anchor catalog for [hologram_body.png], loaded from JSON.
class HologramBodyCatalog {
  const HologramBodyCatalog({
    required this.parts,
    required this.aliases,
    required this.figureBounds,
    this.imageWidth = 437,
    this.imageHeight = 571,
  });

  final Map<String, Offset> parts;
  final Map<String, String> aliases;
  final FigureBounds figureBounds;
  final int imageWidth;
  final int imageHeight;

  double get aspect => imageWidth / imageHeight;

  /// Resolves a [location] key (or alias) to image-normalized coordinates.
  Offset anchorFor(String location) {
    final key = location.toLowerCase().trim();
    if (parts.containsKey(key)) return parts[key]!;
    final alias = aliases[key];
    if (alias != null && parts.containsKey(alias)) return parts[alias]!;
    return const Offset(0.5, 0.35);
  }

  factory HologramBodyCatalog.fromJson(Map<String, dynamic> json) {
    final rawParts = json['parts'] as Map<String, dynamic>;
    final parts = rawParts.map(
      (k, v) => MapEntry(
        k.toLowerCase(),
        Offset(
          (v['x'] as num).toDouble(),
          (v['y'] as num).toDouble(),
        ),
      ),
    );

    final rawAliases = json['aliases'] as Map<String, dynamic>? ?? {};
    final aliases = rawAliases.map(
      (k, v) => MapEntry(k.toLowerCase(), (v as String).toLowerCase()),
    );

    final image = json['image'] as Map<String, dynamic>?;
    final bounds = json['figure_bounds'] as Map<String, dynamic>;

    return HologramBodyCatalog(
      parts: parts,
      aliases: aliases,
      figureBounds: FigureBounds.fromJson(bounds),
      imageWidth: (image?['width'] as num?)?.toInt() ?? 437,
      imageHeight: (image?['height'] as num?)?.toInt() ?? 571,
    );
  }

  static HologramBodyCatalog? _cached;

  static Future<HologramBodyCatalog> load() async {
    if (_cached != null) return _cached!;
    final raw = await rootBundle.loadString(AppAssets.hologramBodyPartsJson);
    _cached = HologramBodyCatalog.fromJson(
      jsonDecode(raw) as Map<String, dynamic>,
    );
    return _cached!;
  }
}

class FigureBounds {
  const FigureBounds({
    required this.left,
    required this.top,
    required this.width,
    required this.height,
  });

  final double left;
  final double top;
  final double width;
  final double height;

  factory FigureBounds.fromJson(Map<String, dynamic> json) {
    return FigureBounds(
      left: (json['left'] as num).toDouble(),
      top: (json['top'] as num).toDouble(),
      width: (json['width'] as num).toDouble(),
      height: (json['height'] as num).toDouble(),
    );
  }

  Offset toImageSpace(Offset figure) {
    return Offset(
      left + figure.dx * width,
      top + figure.dy * height,
    );
  }
}
