import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// A clipped glass capsule; the selection follows a horizontal drag.
class YuuzGlassNav extends StatefulWidget {
  const YuuzGlassNav({super.key, required this.index, required this.onSelected});
  final int index;
  final ValueChanged<int> onSelected;
  @override
  State<YuuzGlassNav> createState() => _YuuzGlassNavState();
}
class _YuuzGlassNavState extends State<YuuzGlassNav> {
  double? _dragIndex;
  static const _labels = ['Home', 'Watchlist', 'Saved'];
  static const _icons = [Icons.home_rounded, Icons.play_circle_outline_rounded, Icons.bookmark_border_rounded];
  void _finish() {
    final next = (_dragIndex ?? widget.index.toDouble()).round().clamp(0, 2).toInt();
    setState(() => _dragIndex = null);
    if (next != widget.index) HapticFeedback.selectionClick();
    widget.onSelected(next);
  }
  @override
  Widget build(BuildContext context) {
    final reduce = MediaQuery.disableAnimationsOf(context);
    return ClipRRect(
      borderRadius: BorderRadius.circular(35),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 17, sigmaY: 17),
        child: DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(35),
            gradient: const LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [Color(0xD9333333), Color(0xE6141414)]),
            border: Border.all(color: Colors.white24),
          ),
          child: Padding(
            padding: const EdgeInsets.all(5),
            child: SizedBox(height: 60, child: LayoutBuilder(builder: (context, bounds) {
              final w = bounds.maxWidth / 3;
              final active = _dragIndex ?? widget.index.toDouble();
              void drag(double x) {
                final next = ((x / w) - .5).clamp(0.0, 2.0).toDouble();
                setState(() => _dragIndex = next);
              }
              return GestureDetector(
                behavior: HitTestBehavior.opaque,
                onHorizontalDragStart: (d) => drag(d.localPosition.dx),
                onHorizontalDragUpdate: (d) => drag(d.localPosition.dx),
                onHorizontalDragEnd: (_) => _finish(),
                onHorizontalDragCancel: () => setState(() => _dragIndex = null),
                child: Stack(children: [
                  AnimatedPositioned(
                    duration: reduce || _dragIndex != null ? Duration.zero : const Duration(milliseconds: 380),
                    curve: Curves.easeOutBack,
                    left: active * w + 2, top: 2, bottom: 2, width: w - 4,
                    child: IgnorePointer(child: DecoratedBox(decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(30),
                      gradient: const LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0xFFFDFDFD), Color(0xFFCECECE)]),
                      border: Border.all(color: Colors.white),
                      boxShadow: const [BoxShadow(color: Color(0x44000000), blurRadius: 12, offset: Offset(0, 4))],
                    ))),
                  ),
                  Row(children: List.generate(3, (i) {
                    final selected = active.round() == i;
                    final color = selected ? const Color(0xFF111111) : const Color(0xFFE2E2E2);
                    return Expanded(child: Semantics(button: true, selected: widget.index == i, label: _labels[i],
                      child: Material(color: Colors.transparent, child: InkWell(
                        borderRadius: BorderRadius.circular(30),
                        onTap: () { if (i != widget.index) HapticFeedback.selectionClick(); widget.onSelected(i); },
                        child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                          Icon(_icons[i], size: 23, color: color),
                          const SizedBox(height: 3),
                          Text(_labels[i], maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(color: color, fontSize: 10, fontWeight: selected ? FontWeight.w800 : FontWeight.w600)),
                        ]),
                      )),
                    ));
                  })),
                ]),
              );
            })),
          ),
        ),
      ),
    );
  }
}
