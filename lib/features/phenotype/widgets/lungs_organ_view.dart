import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../shared/painters/hologram_overlay_painter.dart';
import '../data/lungs_conditions_models.dart';

/// Lungs organ view matching reference UI — clean 3D lungs organ with concentric
/// background grid rings (no blue pedestal), precise anatomical point callouts,
/// and bottom "Lungs Condition" title.
class LungsOrganView extends StatefulWidget {
  const LungsOrganView({
    super.key,
    required this.data,
    this.onHighlightTap,
  });

  final LungsHeroData data;
  final ValueChanged<LungsHighlight>? onHighlightTap;

  static const double _height = 290;

  @override
  State<LungsOrganView> createState() => _LungsOrganViewState();
}

class _LungsOrganViewState extends State<LungsOrganView>
    with TickerProviderStateMixin {
  late final AnimationController _ringSpin;
  late final AnimationController _pulse;

  final GlobalKey _stackKey = GlobalKey();
  final Map<String, GlobalKey> _cardKeys = {};
  Map<String, Rect> _cardRects = {};
  bool _layoutScheduled = false;

  @override
  void initState() {
    super.initState();
    _ringSpin = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 12),
    )..repeat();
    _pulse = AnimationController(
      vsync: this,
      duration: AppMotion.breathe,
    )..repeat(reverse: true);

    for (final h in widget.data.highlights) {
      _cardKeys.putIfAbsent(h.id, GlobalKey.new);
    }
  }

  @override
  void didUpdateWidget(covariant LungsOrganView oldWidget) {
    super.didUpdateWidget(oldWidget);
    for (final h in widget.data.highlights) {
      _cardKeys.putIfAbsent(h.id, GlobalKey.new);
    }
  }

  @override
  void dispose() {
    _ringSpin.dispose();
    _pulse.dispose();
    super.dispose();
  }

  Map<String, Rect> _measureCards() {
    final stackBox =
        _stackKey.currentContext?.findRenderObject() as RenderBox?;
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

  Offset _cardEdge(LungsHighlight h, Map<String, Rect> cardRects) {
    final card = cardRects[h.id];
    if (card == null) return Offset.zero;
    return Offset(h.tagOnLeft ? card.right : card.left, card.center.dy);
  }

  Offset _hotspotOffset(LungsHighlight h, Rect organBounds) {
    return Offset(
      organBounds.left + (organBounds.width * h.anchor.dx),
      organBounds.top + (organBounds.height * h.anchor.dy),
    );
  }

  Offset _tagPos(
    LungsHighlight h,
    Offset hotspot,
    Size area,
    Map<String, Rect> cardRects,
  ) {
    final measured = cardRects[h.id];
    final cardW = measured?.width ?? (h.isInfo ? 135.0 : 115.0);
    final cardH = measured?.height ?? (h.isInfo ? 72.0 : 44.0);
    const edgePad = 4.0;

    final top = (hotspot.dy - cardH * 0.42)
        .clamp(0.0, math.max(0.0, area.height - cardH - 8.0))
        .toDouble();

    if (h.tagOnLeft) {
      return Offset(edgePad, top);
    }
    return Offset(area.width - edgePad - cardW, top);
  }

  Color _colorFor(LungsHighlight h) =>
      h.isInfo ? const Color(0xFF00FF44) : const Color(0xFFFF3B3B);

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: LungsOrganView._height,
      width: double.infinity,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final area = Size(constraints.maxWidth, LungsOrganView._height);
          final organRect = Rect.fromCenter(
            center: Offset(area.width * 0.50, area.height * 0.45),
            width: math.min(area.width * 0.48, 170.0),
            height: math.min(area.height * 0.65, 195.0),
          );

          final hotspots = {
            for (final h in widget.data.highlights)
              h.id: _hotspotOffset(h, organRect),
          };

          _scheduleLayoutUpdate();

          return AnimatedBuilder(
            animation: Listenable.merge([_ringSpin, _pulse]),
            builder: (context, _) {
              return Stack(
                key: _stackKey,
                clipBehavior: Clip.none,
                children: [
                  // 1. 3D Rotating Sci-Fi Pedestal Platform at Base
                  Positioned.fill(
                    child: IgnorePointer(
                      child: CustomPaint(
                        painter: PlatformRingOverlayPainter(
                          ringT: _ringSpin.value,
                          centerYFactor: 0.74,
                          drawPedestalOnly: true,
                        ),
                      ),
                    ),
                  ),

                  // 2. 3D Matte Lungs Organ Image Graphic
                  Positioned.fromRect(
                    rect: organRect,
                    child: Image.asset(
                      widget.data.imageAsset,
                      fit: BoxFit.contain,
                      filterQuality: FilterQuality.high,
                    ),
                  ),

                  // 3. Connecting Leader Lines Painter
                  Positioned.fill(
                    child: IgnorePointer(
                      child: CustomPaint(
                        painter: CalloutLinksPainter(
                          pulse: _pulse.value,
                          highlights: [
                            for (final h in widget.data.highlights)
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

                  // 4. Interactive Hotspot Touch Targets
                  for (final h in widget.data.highlights)
                    Positioned(
                      left: hotspots[h.id]!.dx - 22,
                      top: hotspots[h.id]!.dy - 22,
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
                            width: 44,
                            height: 44,
                          ),
                        ),
                      ),
                    ),

                  // 5. Floating Callout Cards
                  for (final h in widget.data.highlights)
                    _buildTagCard(
                      h,
                      hotspots[h.id]!,
                      area,
                      _cardRects,
                    ),
                ],
              );
            },
          );
        },
      ),
    );
  }

  Widget _buildTagCard(
    LungsHighlight h,
    Offset hotspot,
    Size area,
    Map<String, Rect> cardRects,
  ) {
    final pos = _tagPos(h, hotspot, area, cardRects);

    return Positioned(
      left: pos.dx,
      top: pos.dy,
      child: GestureDetector(
        onTap: widget.onHighlightTap != null
            ? () => widget.onHighlightTap!(h)
            : null,
        child: _LungsCalloutCard(
          key: _cardKeys[h.id],
          highlight: h,
        ),
      ),
    );
  }
}

class _LungsCalloutCard extends StatelessWidget {
  const _LungsCalloutCard({
    super.key,
    required this.highlight,
  });

  final LungsHighlight highlight;

  @override
  Widget build(BuildContext context) {
    final color = highlight.isInfo
        ? const Color(0xFF00FF44)
        : const Color(0xFFFF3B3B);

    return Container(
      constraints: BoxConstraints(
        maxWidth: highlight.isInfo ? 145.0 : 130.0,
      ),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: const Color(0xF4080D0B),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color, width: 1.2),
        boxShadow: [
          BoxShadow(
            color: color.withValues(alpha: 0.30),
            blurRadius: 10,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            highlight.label,
            style: const TextStyle(
              fontFamily: AppFonts.display,
              color: Colors.white,
              fontSize: 10.5,
              fontWeight: FontWeight.w700,
              height: 1.30,
              letterSpacing: 0.1,
            ),
          ),
          if (highlight.action != null) ...[
            const SizedBox(height: 5),
            Text(
              highlight.action!,
              style: TextStyle(
                fontFamily: AppFonts.display,
                color: color,
                fontSize: 9.0,
                fontWeight: FontWeight.w800,
                letterSpacing: 0.2,
                shadows: [
                  Shadow(
                    color: color.withValues(alpha: 0.6),
                    blurRadius: 4,
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

