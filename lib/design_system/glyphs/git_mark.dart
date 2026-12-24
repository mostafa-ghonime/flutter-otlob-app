import 'package:material_ui/material_ui.dart';
import 'package:otlob_app/design_system/tokens/colors.dart';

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
          color ?? IconTheme.of(context).color ?? OtlobColors.markInk,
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
    final unit = size.shortestSide;
    final stroke = unit * 0.15;
    final line = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round;
    final dot = Paint()..color = color;

    final trunkTop = Offset(unit * 0.28, unit * 0.18);
    final trunkBottom = Offset(unit * 0.28, unit * 0.82);
    final branch = Offset(unit * 0.74, unit * 0.42);
    final join = Offset(unit * 0.28, unit * 0.62);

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
