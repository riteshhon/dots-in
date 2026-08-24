import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../core/constants/app_assets.dart';
import '../../core/theme/app_spacing.dart';
import '../../features/phenotype/data/phenotype_models.dart';
import '../painters/hologram_overlay_painter.dart';
import 'condition_callout.dart';

/// Hologram body with JSON-driven condition callouts pinned to anatomical hotspots.
class HologramBodyView extends StatefulWidget {
  const HologramBodyView({
    super.key,
    this.highlights = const [],
    this.onHighlightTap,
  });

  final List<BodyHighlight> highlights;
  final ValueChanged<BodyHighlight>? onHighlightTap;

  @override
  State<HologramBodyView> createState() => _HologramBodyViewState();
}

class _HologramBodyViewState extends State<HologramBodyView>
    with TickerProviderStateMixin {
  late final AnimationController _float;
  late final AnimationController _enter;
  late final AnimationController _pulse;

  static const double _height = 460;

  /// Matches `assets/images/hologram_body.png` (437×571).
  static const double _fallbackAspect = 437 / 571;
  static const double _bottomInset = 2;
  static const double _widthFactor = 0.90;

  Size? _imageSize;
  final GlobalKey _stackKey = GlobalKey();
  final Map<String, GlobalKey> _cardKeys = {};
  Map<String, Rect> _cardRects = {};
  bool _layoutScheduled = false;

  @override
  void initState() {
    super.initState();
    _float = AnimationController(vsync: this, duration: AppMotion.float)
      ..repeat();
    _enter = AnimationController(vsync: this, duration: AppMotion.slow)
      ..forward();
    _pulse = AnimationController(vsync: this, duration: AppMotion.breathe)
      ..repeat(reverse: true);
    for (final h in widget.highlights) {
      _cardKeys.putIfAbsent(h.id, GlobalKey.new);
    }
    _resolveImageSize();
  }

  @override
  void didUpdateWidget(covariant HologramBodyView oldWidget) {
    super.didUpdateWidget(oldWidget);
    for (final h in widget.highlights) {
      _cardKeys.putIfAbsent(h.id, GlobalKey.new);
    }
  }

  Future<void> _resolveImageSize() async {
    final stream = AssetImage(
      AppAssets.hologramBody,
    ).resolve(ImageConfiguration.empty);
    late ImageStreamListener listener;
    listener = ImageStreamListener((info, _) {
      if (!mounted) return;
      setState(() {
        _imageSize = Size(
          info.image.width.toDouble(),
          info.image.height.toDouble(),
        );
      });
      stream.removeListener(listener);
    });
    stream.addListener(listener);
  }

  @override
  void dispose() {
    _float.dispose();
    _enter.dispose();
    _pulse.dispose();
    super.dispose();
  }

  Rect _bodyRect(Size area) {
    final aspect = _imageSize == null
        ? _fallbackAspect
        : _imageSize!.width / _imageSize!.height;
    final maxW = area.width * _widthFactor;
    var dispH = area.height - _bottomInset;
    var dispW = dispH * aspect;
    if (dispW > maxW) {
      dispW = maxW;
      dispH = dispW / aspect;
    }
    final left = (area.width - dispW) * 0.5;
    final top = area.height - dispH - _bottomInset;
    return Rect.fromLTWH(left, top, dispW, dispH);
  }

  /// Actual painted image bounds inside [box] when using [BoxFit.contain].
  Rect _fittedImageRect(Rect box) {
    final imageAspect = _imageSize == null
        ? _fallbackAspect
        : _imageSize!.width / _imageSize!.height;
    final boxAspect = box.width / box.height;

    if (boxAspect > imageAspect) {
      final height = box.height;
      final width = height * imageAspect;
      return Rect.fromCenter(center: box.center, width: width, height: height);
    }

    final width = box.width;
    final height = width / imageAspect;
    return Rect.fromCenter(center: box.center, width: width, height: height);
  }

  Offset _hotspot(BodyHighlight h, Rect shiftedBody) {
    final norm = h.anchor.normalized;
    final image = _fittedImageRect(shiftedBody);
    return Offset(
      image.left + norm.dx * image.width,
      image.top + norm.dy * image.height,
    );
  }

  Offset _tagPos(
    BodyHighlight h,
    Offset hotspot,
    Size area,
    Map<String, Rect> cardRects,
  ) {
    final measured = cardRects[h.id];
    final cardW = measured?.width ?? (h.isInfo ? 170.0 : 140.0);
    final cardH = measured?.height ?? (h.isInfo ? 72.0 : 36.0);
    const edgePad = 4.0;

    final top = (hotspot.dy - cardH * 0.5)
        .clamp(4.0, math.max(4.0, area.height - cardH - 4.0))
        .toDouble();

    if (h.tagOnLeft) {
      return Offset(edgePad, top);
    }
    return Offset(area.width - edgePad - cardW, top);
  }

  Map<String, Rect> _measureCards() {
    final stackBox = _stackKey.currentContext?.findRenderObject() as RenderBox?;
    if (stackBox == null || !stackBox.hasSize) return _cardRects;

    final origin = stackBox.localToGlobal(Offset.zero);
    final out = <String, Rect>{};
    for (final e in _cardKeys.entries) {
      final ctx = e.value.currentContext;
      final box = ctx?.findRenderObject() as RenderBox?;
      if (box == null || !box.hasSize) continue;
      out[e.key] = (box.localToGlobal(Offset.zero) - origin) & box.size;
    }
    return out;
  }

  void _scheduleLayoutUpdate() {
    if (_layoutScheduled) return;
    _layoutScheduled = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _layoutScheduled = false;
      if (!mounted) return;
      final next = _measureCards();
      if (next.length != _cardRects.length ||
          next.entries.any((e) => _cardRects[e.key] != e.value)) {
        setState(() => _cardRects = next);
      }
    });
  }

  Color _colorFor(BodyHighlight h) =>
      h.isInfo ? const Color(0xFF6BFF00) : const Color(0xFFFF3B3B);

  Offset _cardEdge(BodyHighlight h, Map<String, Rect> cardRects) {
    final card = cardRects[h.id];
    if (card == null) {
      return Offset.zero;
    }
    return Offset(h.tagOnLeft ? card.right : card.left, card.center.dy);
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: _height,
      width: double.infinity,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final area = Size(constraints.maxWidth, _height);
          final body = _bodyRect(area);

          return AnimatedBuilder(
            animation: Listenable.merge([_float, _enter, _pulse]),
            builder: (context, _) {
              final appear = Curves.easeOutCubic.transform(_enter.value);
              final floatY = math.sin(_float.value * math.pi * 2) * 1.2;
              final shiftedBody = body.shift(Offset(0, floatY));

              final hotspots = {
                for (final h in widget.highlights)
                  h.id: _hotspot(h, shiftedBody),
              };

              _scheduleLayoutUpdate();

              return Opacity(
                opacity: appear,
                child: Stack(
                  key: _stackKey,
                  clipBehavior: Clip.none,
                  children: [
                    Positioned.fromRect(
                      rect: shiftedBody,
                      child: RepaintBoundary(
                        child: Image.asset(
                          AppAssets.hologramBody,
                          fit: BoxFit.contain,
                          filterQuality: FilterQuality.high,
                          gaplessPlayback: true,
                          excludeFromSemantics: true,
                        ),
                      ),
                    ),
                    Positioned.fill(
                      child: IgnorePointer(
                        child: CustomPaint(
                          painter: CalloutLinksPainter(
                            pulse: _pulse.value,
                            highlights: [
                              for (final h in widget.highlights)
                                (
                                  id: h.id,
                                  hotspot: hotspots[h.id]!,
                                  cardEdge: _cardEdge(h, _cardRects),
                                  color: _colorFor(h),
                                  isInfo: h.isInfo,
                                ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    for (var i = 0; i < widget.highlights.length; i++)
                      _buildHotspot(
                        widget.highlights[i],
                        hotspots[widget.highlights[i].id]!,
                      ),
                    for (var i = 0; i < widget.highlights.length; i++)
                      _buildTag(
                        widget.highlights[i],
                        hotspots[widget.highlights[i].id]!,
                        area,
                        _cardRects,
                        i,
                        appear,
                      ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }

  Widget _buildTag(
    BodyHighlight h,
    Offset hotspot,
    Size area,
    Map<String, Rect> cardRects,
    int index,
    double appear,
  ) {
    final stagger = ((index + 1) * 0.12).clamp(0.0, 0.45);
    final cardAppear = ((appear - stagger) / (1.0 - stagger)).clamp(0.0, 1.0);
    final scale = Curves.easeOutBack.transform(cardAppear);
    final pos = _tagPos(h, hotspot, area, cardRects);

    return Positioned(
      left: pos.dx,
      top: pos.dy,
      child: Transform.scale(
        scale: scale,
        alignment: h.tagOnLeft ? Alignment.centerLeft : Alignment.centerRight,
        child: ConditionCallout(
          key: _cardKeys[h.id],
          highlight: h,
          onTap: widget.onHighlightTap != null
              ? () => widget.onHighlightTap!(h)
              : null,
        ),
      ),
    );
  }

  Widget _buildHotspot(BodyHighlight h, Offset hotspot) {
    const size = 44.0;

    return Positioned(
      left: hotspot.dx - size / 2,
      top: hotspot.dy - size / 2,
      child: MouseRegion(
        cursor: widget.onHighlightTap != null
            ? SystemMouseCursors.click
            : MouseCursor.defer,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: widget.onHighlightTap != null
              ? () => widget.onHighlightTap!(h)
              : null,
          child: const SizedBox(
            width: size,
            height: size,
          ),
        ),
      ),
    );
  }
}
