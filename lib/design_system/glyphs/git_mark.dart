import 'package:material_ui/material_ui.dart';

/// A branch mark, drawn: one trunk and one branch, the way the git itself is
/// drawn rather than any one host's logo.
///
/// The social buttons used to point at `assets/icons/github.svg` and
/// `assets/icons/gitlab.svg`. Those files were removed with the borrowed
/// assets, so the first screen a person sees was asking the painter for an
/// asset that is not in the bundle. This mark is drawn in the app's own line
/// weight, so it cannot go missing and it is not somebody's trademark.
class GitMark extends StatelessWidget {
  const GitMark({this.size = 18, this.color, super.key});

  final double size;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _GitMarkPainter(
          color ?? IconTheme.of(context).color ?? const Color(0xFF16233A),
        ),
      ),
    );
  }
}

class _GitMarkPainter extends CustomPainter {
  const _GitMarkPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final double unit = size.shortestSide;
    final double stroke = unit * 0.15;
    final Paint line = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round;
    final Paint dot = Paint()..color = color;

    final Offset trunkTop = Offset(unit * 0.28, unit * 0.18);
    final Offset trunkBottom = Offset(unit * 0.28, unit * 0.82);
    final Offset branch = Offset(unit * 0.74, unit * 0.42);
    final Offset join = Offset(unit * 0.28, unit * 0.62);

    canvas.drawLine(trunkTop, trunkBottom, line);
    canvas.drawPath(
      Path()
        ..moveTo(branch.dx, branch.dy)
        ..quadraticBezierTo(branch.dx, join.dy, join.dx, join.dy),
      line,
    );
    canvas.drawCircle(trunkTop, unit * 0.17, dot);
    canvas.drawCircle(trunkBottom, unit * 0.17, dot);
    canvas.drawCircle(branch, unit * 0.17, dot);
  }

  @override
  bool shouldRepaint(_GitMarkPainter oldDelegate) => oldDelegate.color != color;
}
