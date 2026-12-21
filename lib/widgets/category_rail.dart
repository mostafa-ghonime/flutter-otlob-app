import 'dart:async';

import 'package:material_ui/material_ui.dart';

import 'package:otlob_app/models/category_item.dart';
import 'package:otlob_app/motion/app_motion.dart';
import 'package:otlob_app/theme/app_text_styles.dart';
import 'package:otlob_app/widgets/category_chip.dart';

/// The categories, as a row the reader moves.
///
/// It used to drift on its own. It does not any more: the drift belongs to the
/// Brands band alone, so the two sections read as two different behaviours at a
/// glance rather than the same one twice, and a rail that stands still cannot
/// hand the reader a tile that slides out from under a finger or looks disabled
/// at the edge. What it keeps is the entrance, the press and the expansion, and
/// it comes to rest on a tile boundary after a drag.
///
/// Three things
/// make that safe rather than annoying:
///
/// It yields. A finger on the row stops it at once, and it eases back to speed
/// after the finger leaves rather than jumping, because a row that slides under
/// a thumb is a row you cannot press and these tiles exist to be pressed.
///
/// It loops without a seam. The tiles are laid out twice and the row moves by
/// one list's width before wrapping, so the wrap is invisible: what leaves on
/// the left is what has already arrived on the right.
///
/// It respects the platform. When the device asks for reduced motion the row
/// stands still and the person scrolls it themselves. That setting is the one
/// people set because motion makes them unwell, so it is not overridable.
class CategoryRail extends StatefulWidget {
  const CategoryRail({
    required this.categories,
    required this.onTap,
    this.selectedId,
    super.key,
  });

  final List<CategoryItem> categories;
  final ValueChanged<CategoryItem> onTap;

  /// The category the screen is showing, filled in ink.
  final String? selectedId;

  /// Space between two tiles.
  static const double gap = 16;

  /// The drift, in points per second. Chosen by eye against the real screen:
  /// at 14 the row takes about half a minute to cross a phone, which reads as
  /// breathing rather than as a ticker, and it is still moving in a frame taken
  /// two seconds later, which is what separates it from a row that has stalled.
  static const double speed = 14;

  @override
  State<CategoryRail> createState() => _CategoryRailState();
}

class _CategoryRailState extends State<CategoryRail> {
  final ScrollController _scroll = ScrollController();
  final GlobalKey _firstCopy = GlobalKey();

  /// One list's width, including the gap after it: the distance the row travels
  /// before it can start again without a seam.
  double _wrapAt = 0;

  bool _allowed = true;
  bool _touching = false;
  bool _driving = false;

  @override
  void initState() {
    super.initState();
    _scroll.addListener(_watchEdges);
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _measure());
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Reduced motion: the row stands still. Read on every dependency change
    // because the setting can be switched while the app is running.
    _allowed = !(MediaQuery.maybeDisableAnimationsOf(context) ?? false);
  }

  @override
  void didUpdateWidget(CategoryRail old) {
    super.didUpdateWidget(old);
    WidgetsBinding.instance.addPostFrameCallback((_) => _measure());
  }

  void _measure() {
    if (!mounted) {
      return;
    }
    final box = _firstCopy.currentContext?.findRenderObject();
    final width = box is RenderBox && box.hasSize ? box.size.width : 0.0;
    final wrapAt = width + CategoryRail.gap;
    if (box is RenderBox && box.hasSize) {
      final List<double> stops = <double>[];
      for (final GlobalKey key in _tileKeys) {
        final RenderObject? tile = key.currentContext?.findRenderObject();
        if (tile is! RenderBox || !tile.hasSize) {
          continue;
        }
        final Offset at = tile.localToGlobal(Offset.zero, ancestor: box);
        stops.add(at.dx);
      }
      if (stops.isNotEmpty) {
        _stops = stops;
      }
    }
    if (wrapAt != _wrapAt) {
      setState(() => _wrapAt = wrapAt);
    }
  }

  /// The row stops where it is, and stays there.
  void _stop() {
    _driving = false;
    if (_scroll.hasClients) {
      // Cancels an in-flight animateTo and leaves the position where the
      // finger found it, which is the whole point of yielding.
      _scroll.jumpTo(_scroll.offset);
    }
  }

  /// Snap to the nearest tile once the finger leaves.
  ///
  /// The rail is a row the reader moves now; the continuous drift belongs to
  /// the Brands band alone, which is what makes the two sections different at a
  /// glance. What a moved row still owes the reader is a resting place: it
  /// comes to rest on a tile boundary rather than wherever momentum ran out, so
  /// a tile is never left cut in half at the edge.
  void _snap() {
    if (!_scroll.hasClients || _stops.isEmpty || !_allowed) {
      return;
    }
    final double at = _scroll.offset;
    double best = _stops.first;
    for (final double stop in _stops) {
      if ((stop - at).abs() < (best - at).abs()) {
        best = stop;
      }
    }
    if ((best - at).abs() < 0.5) {
      return;
    }
    _scroll.animateTo(
      best.clamp(0.0, _scroll.position.maxScrollExtent),
      duration: const Duration(milliseconds: 260),
      curve: AppMotion.settle.curve,
    );
  }

  GlobalKey _keyFor(int index) {
    while (_tileKeys.length <= index) {
      _tileKeys.add(GlobalKey(debugLabel: 'rail-tile-${_tileKeys.length}'));
    }
    return _tileKeys[index];
  }

  /// The left edge of every tile in the first copy, in scroll content
  /// coordinates. Measured from the render objects rather than assumed, because
  /// a tile is as wide as its own name.
  final List<GlobalKey> _tileKeys = <GlobalKey>[];
  List<double> _stops = <double>[];

  /// Whether the row has content off each edge. The mask is built from this,
  /// because a fade on an edge with nothing beyond it only makes the first tile
  /// look disabled.
  bool _hasBefore = false;
  bool _hasAfter = true;

  void _watchEdges() {
    if (!_scroll.hasClients) {
      return;
    }
    final bool before = _scroll.offset > 1;
    final bool after = _scroll.offset < _scroll.position.maxScrollExtent - 1;
    if (before != _hasBefore || after != _hasAfter) {
      setState(() {
        _hasBefore = before;
        _hasAfter = after;
      });
    }
  }

  void _hold() {
    setState(() => _touching = true);
    _stop();
  }

  void _release() {
    if (!mounted) {
      return;
    }
    setState(() => _touching = false);
    _snap();
  }

  @override
  void dispose() {
    _driving = false;
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // The rail grows with the label when the reader asks for larger text,
    // rather than clipping it at the frame's 100.
    final height =
        CategorySquareTile.minWidth +
        9 +
        18 +
        (MediaQuery.textScalerOf(context).scale(11) - 11) * 2.4;
    final tiles = widget.categories;
    return SizedBox(
      height: height,
      child: MouseRegion(
        // A row that drifts under a resting pointer hands the reader a tile
        // that slides out from under the cursor and a hover that flickers as it
        // goes. The pointer holds the row still, the way a finger does.
        onEnter: (_) => _hold(),
        onExit: (_) => _release(),
        child: Listener(
          onPointerDown: (_) => _hold(),
          onPointerUp: (_) => _release(),
          onPointerCancel: (_) => _release(),
          // A drifting row always has a tile crossing the edge, and a tile cut
          // with a straight edge reads as a mistake on every frame. The mask
          // dissolves the first and last twelve points into the page, so the
          // boundary is an edge rather than a cut.
          child: LayoutBuilder(
            builder: (context, constraints) => ShaderMask(
              blendMode: BlendMode.dstIn,
              // The rect is the viewport's, not the scrolling child's: the child is
              // wider than the screen, so a shader built from its own rect put the
              // fade at the far ends of the row instead of at the edges a reader
              // sees, which left the label under the edge cut rather than faded.
              shaderCallback: (rect) =>
                  LinearGradient(
                    begin: Alignment.centerLeft,
                    end: Alignment.centerRight,
                    colors: <Color>[
                      // An edge only fades when there is something beyond it:
                      // at the start of the row the first tile is whole, which
                      // is what a reader expects of a list they have not moved.
                      _hasBefore
                          ? const Color(0x00000000)
                          : const Color(0xFF000000),
                      _hasBefore
                          ? const Color(0x00000000)
                          : const Color(0xFF000000),
                      const Color(0xFF000000),
                      const Color(0xFF000000),
                      _hasAfter
                          ? const Color(0x00000000)
                          : const Color(0xFF000000),
                      _hasAfter
                          ? const Color(0x00000000)
                          : const Color(0xFF000000),
                    ],
                    // Wide enough that a tile crossing the edge is a shadow rather
                    // than a chopped icon with a stray letter under it: the row
                    // drifts, so there is always a tile half in view.
                    // A narrow edge: wide enough to soften a tile crossing out,
                    // not wide enough to wash out the tile sitting there.
                    stops: <double>[0, 0.04, 0.10, 0.90, 0.96, 1],
                  ).createShader(
                    Rect.fromLTWH(0, 0, constraints.maxWidth, rect.height),
                  ),
              child: NotificationListener<ScrollEndNotification>(
                onNotification: (ScrollEndNotification note) {
                  _snap();
                  return false;
                },
                child: SingleChildScrollView(
                  controller: _scroll,
                  scrollDirection: Axis.horizontal,
                  physics: const BouncingScrollPhysics(),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Row(
                        key: _firstCopy,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          for (int i = 0; i < tiles.length; i++) ...<Widget>[
                            CategorySquareTile(
                              key: _keyFor(i),
                              category: tiles[i],
                              selected: tiles[i].id == widget.selectedId,
                              onTap: () => widget.onTap(tiles[i]),
                            ),
                            const SizedBox(width: CategoryRail.gap),
                          ],
                        ],
                      ),
                      // The second copy is what makes the wrap invisible.
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          for (final category in tiles) ...<Widget>[
                            CategorySquareTile(
                              category: category,
                              selected: category.id == widget.selectedId,
                              onTap: () => widget.onTap(category),
                            ),
                            const SizedBox(width: CategoryRail.gap),
                          ],
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
