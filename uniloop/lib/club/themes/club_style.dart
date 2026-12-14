import 'dart:math' as math;
import 'package:flutter/material.dart';

/// Persist the stable enum name, never a color or an icon code point.
enum ClubStyle {
  pixel('Pixel', Icons.developer_board, 0xff2456b4, 0xffef5347),
  terminal('Terminal', Icons.terminal, 0xff006852, 0xff64f5b1),
  circuit('Circuit', Icons.smart_toy_outlined, 0xff944007, 0xffffbd54),
  orbit('Orbit', Icons.auto_awesome, 0xff49328e, 0xffd7baff),
  sound('Soundwave', Icons.piano_outlined, 0xff94245b, 0xffffa4d9),
  motion('Motion', Icons.directions_run, 0xffb03140, 0xffffb979),
  stage('Stage', Icons.theater_comedy_outlined, 0xff781c36, 0xfff3c078),
  crease('Crease', Icons.sports_cricket, 0xff115e73, 0xff9aeee5),
  pitch('Pitch', Icons.sports_soccer, 0xff236039, 0xffc0ef77),
  track('Track', Icons.directions_run, 0xffaa3d1f, 0xffffce84),
  network('Network', Icons.hub_outlined, 0xff604198, 0xffb6cdff),
  bloom('Bloom', Icons.spa_outlined, 0xff376658, 0xffe5f4ab);

  const ClubStyle(this.label, this.icon, this._base, this._detail);
  final String label;
  final IconData icon;
  final int _base, _detail;
  Color get color => Color(_base);
  Color get detail => Color(_detail);
  static ClubStyle resolve(Object? key) =>
      values.firstWhere((s) => s.name == key, orElse: () => network);
  Color accent(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark
      ? Color.lerp(color, detail, .76)!
      : color;
  bool get geometric => this == terminal || this == circuit || this == track;
  double get radius => geometric ? 6 : 21;
}

/// The same motif is used on the council directory, the page and its preview.
class ClubBanner extends StatelessWidget {
  const ClubBanner({super.key, required this.style, required this.child});
  final ClubStyle style;
  final Widget child;

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(style.radius),
    child: DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [Color.lerp(style.color, Colors.black, .46)!, style.color],
        ),
      ),
      child: CustomPaint(
        painter: _Motif(style),
        child: DefaultTextStyle.merge(
          style: const TextStyle(color: Colors.white),
          child: IconTheme(
            data: const IconThemeData(color: Colors.white),
            child: child,
          ),
        ),
      ),
    ),
  );
}

class _Motif extends CustomPainter {
  const _Motif(this.style);
  final ClubStyle style;
  @override
  void paint(Canvas c, Size size) {
    c.clipRect(Offset.zero & size);
    final scale = math.min(size.height / 120, size.width / 385);
    c.translate(size.width - 48 * scale, size.height * .5);
    c.scale(scale);
    final p = Paint()
      ..color = style.detail.withValues(alpha: .48)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    void line(double x, double y, double xx, double yy) =>
        c.drawLine(Offset(x, y), Offset(xx, yy), p);
    void dot(double x, double y, double r) => c.drawCircle(Offset(x, y), r, p);
    switch (style) {
      case ClubStyle.pixel:
        for (final (i, color) in const [
          0xff4285f4,
          0xffea4335,
          0xfffbbc04,
          0xff34a853,
        ].indexed) {
          c.drawRect(
            Rect.fromLTWH(-52 + i * 23, -10, 19, 19),
            Paint()..color = Color(color),
          );
        }
      case ClubStyle.terminal:
        p.strokeWidth = 5;
        line(-44, -22, -20, 0);
        line(-20, 0, -44, 22);
        line(-10, 22, 22, 22);
      case ClubStyle.circuit:
        for (var i = -2; i <= 2; i++) {
          final y = i * 18.0;
          line(64, y, -4, y);
          line(-4, y, -24, y + 12);
          line(-24, y + 12, -38, y + 12);
          dot(-43, y + 12, 5);
        }
      case ClubStyle.orbit:
        c.rotate(-.55);
        dot(0, 0, 31);
        c.drawOval(
          Rect.fromCenter(center: Offset.zero, width: 146, height: 24),
          p,
        );
        dot(-40, -46, 4);
        dot(56, 38, 3);
      case ClubStyle.sound:
        p
          ..strokeWidth = 4
          ..strokeCap = StrokeCap.round;
        for (int i = 0; i < 18; i++) {
          final h = 6 + math.sin(i * .8).abs() * 32;
          line(i * 7 - 61, -h, i * 7 - 61, h);
        }
      case ClubStyle.motion:
        p.strokeWidth = 8;
        for (int i = 0; i < 4; i++) {
          c.drawArc(
            Rect.fromCircle(center: Offset(38, 38), radius: 32 + i * 17),
            math.pi,
            2.2,
            false,
            p,
          );
        }
      case ClubStyle.stage:
        for (int i = 0; i < 5; i++) {
          c.drawPath(
            Path()
              ..moveTo(-48 + i * 18, -80)
              ..quadraticBezierTo(-40 + i * 16, 0, 38, 22)
              ..lineTo(-12 + i * 16, 90),
            p,
          );
        }
      case ClubStyle.crease:
        c.rotate(.35);
        dot(0, 0, 36);
        for (final x in [-4.0, 4.0]) {
          line(x, -35, x, 35);
        }
        for (var i = -4; i <= 4; i++) {
          line(-8, i * 7 - 2, 8, i * 7 + 2);
        }
      case ClubStyle.pitch:
        c.drawRect(Rect.fromLTWH(-53, -45, 106, 90), p);
        line(0, -45, 0, 45);
        dot(0, 0, 18);
        c.drawRect(Rect.fromLTWH(-53, -20, 18, 40), p);
      case ClubStyle.track:
        for (int i = 0; i < 6; i++) {
          final r = 18 + i * 10.0;
          c.drawPath(
            Path()
              ..moveTo(-r, 90)
              ..lineTo(-r, 0)
              ..arcToPoint(Offset(0, -r), radius: Radius.circular(r))
              ..lineTo(60, -r),
            p,
          );
        }
      case ClubStyle.network:
        const nodes = [
          Offset(-42, 28),
          Offset(-28, -31),
          Offset(29, -42),
          Offset(38, 26),
          Offset(-6, 46),
        ];
        for (final n in nodes) {
          c.drawLine(Offset.zero, n, p);
          dot(n.dx, n.dy, 7);
        }
        c.drawPath(Path()..addPolygon(nodes, true), p);
      case ClubStyle.bloom:
        for (var i = 0; i < 8; i++) {
          c.rotate(math.pi / 4);
          c.drawOval(Rect.fromLTWH(-13, -54, 26, 53), p);
        }
    }
  }

  @override
  bool shouldRepaint(_Motif old) => old.style != style;
}
