import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import 'app_config.dart';

/// The app's pictures, drawn in code in one hand.
///
/// Every picture is a short list of shapes on a 100 x 100 grid: bold rounded
/// outlines in ink, flat fills in the app's three drawing colours, nothing
/// written inside the drawing, so the same picture reads in Arabic and English
/// and in either direction. Because it is code, a picture stays sharp from a
/// 20 px chip to a card a parent holds up across the room.
///
/// A picture is drawn on a tinted badge (see [PictureBadge]), so "paper" fills
/// punch through to the badge colour and the drawing sits in the badge rather
/// than on top of it.
enum ArtPaint { ink, teal, coral, marigold, paper, none }

class ArtPalette {
  const ArtPalette({
    required this.ink,
    required this.teal,
    required this.coral,
    required this.marigold,
    required this.paper,
  });

  final Color ink, teal, coral, marigold, paper;

  Color colorOf(ArtPaint paint) => switch (paint) {
    ArtPaint.ink => ink,
    ArtPaint.teal => teal,
    ArtPaint.coral => coral,
    ArtPaint.marigold => marigold,
    ArtPaint.paper => paper,
    ArtPaint.none => const Color(0x00000000),
  };

  static ArtPalette of(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    return ArtPalette(
      ink: dark ? AppConfig.artInkDark : AppConfig.artInkLight,
      teal: dark ? AppConfig.artTealDark : AppConfig.artTealLight,
      coral: dark ? AppConfig.artCoralDark : AppConfig.artCoralLight,
      marigold: dark ? AppConfig.artMarigoldDark : AppConfig.artMarigoldLight,
      paper: dark ? AppConfig.artPaperDark : AppConfig.artPaperLight,
    );
  }

  ArtPalette onPaper(Color background) => ArtPalette(
    ink: ink,
    teal: teal,
    coral: coral,
    marigold: marigold,
    paper: background,
  );
}

/// One shape of a picture. The outline width is fixed in grid units, so a
/// picture keeps the same weight at every size.
const double kArtStroke = 7;

abstract class ArtOp {
  const ArtOp();
  void draw(Canvas canvas, Size size, ArtPalette palette);
}

class _CircleOp extends ArtOp {
  const _CircleOp(this.cx, this.cy, this.r, this.fill, this.stroke);
  final double cx, cy, r;
  final ArtPaint fill, stroke;

  @override
  void draw(Canvas canvas, Size size, ArtPalette palette) {
    final s = size.width / 100;
    final center = Offset(cx * s, cy * s);
    if (fill != ArtPaint.none) {
      canvas.drawCircle(center, r * s, Paint()..color = palette.colorOf(fill));
    }
    if (stroke != ArtPaint.none) {
      canvas.drawCircle(
        center,
        (r - kArtStroke / 2) * s,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = kArtStroke * s
          ..strokeCap = StrokeCap.round
          ..color = palette.colorOf(stroke),
      );
    }
  }
}

class _BoxOp extends ArtOp {
  const _BoxOp(this.x, this.y, this.w, this.h, this.rad, this.fill, this.stroke);
  final double x, y, w, h, rad;
  final ArtPaint fill, stroke;

  @override
  void draw(Canvas canvas, Size size, ArtPalette palette) {
    final s = size.width / 100;
    final rect = RRect.fromRectAndRadius(
      Rect.fromLTWH(x * s, y * s, w * s, h * s),
      Radius.circular(rad * s),
    );
    if (fill != ArtPaint.none) {
      canvas.drawRRect(rect, Paint()..color = palette.colorOf(fill));
    }
    if (stroke != ArtPaint.none) {
      final inset = kArtStroke / 2 * s;
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(
            x * s + inset,
            y * s + inset,
            w * s - inset * 2,
            h * s - inset * 2,
          ),
          Radius.circular(math.max(0, rad * s - inset)),
        ),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = kArtStroke * s
          ..color = palette.colorOf(stroke),
      );
    }
  }
}

class _LineOp extends ArtOp {
  const _LineOp(this.pts, this.width, this.color, this.close);
  final List<double> pts;
  final double width;
  final ArtPaint color;
  final bool close;

  @override
  void draw(Canvas canvas, Size size, ArtPalette palette) {
    final s = size.width / 100;
    final path = Path()..moveTo(pts[0] * s, pts[1] * s);
    for (var i = 2; i + 1 < pts.length; i += 2) {
      path.lineTo(pts[i] * s, pts[i + 1] * s);
    }
    if (close) path.close();
    canvas.drawPath(
      path,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = width * s
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..color = palette.colorOf(color),
    );
  }
}

class _PolyOp extends ArtOp {
  const _PolyOp(this.pts, this.fill, this.stroke);
  final List<double> pts;
  final ArtPaint fill, stroke;

  @override
  void draw(Canvas canvas, Size size, ArtPalette palette) {
    final s = size.width / 100;
    final path = Path()..moveTo(pts[0] * s, pts[1] * s);
    for (var i = 2; i + 1 < pts.length; i += 2) {
      path.lineTo(pts[i] * s, pts[i + 1] * s);
    }
    path.close();
    if (fill != ArtPaint.none) {
      canvas.drawPath(path, Paint()..color = palette.colorOf(fill));
    }
    if (stroke != ArtPaint.none) {
      canvas.drawPath(
        path,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = kArtStroke * s
          ..strokeJoin = StrokeJoin.round
          ..strokeCap = StrokeCap.round
          ..color = palette.colorOf(stroke),
      );
    }
  }
}

class _ArcOp extends ArtOp {
  const _ArcOp(this.cx, this.cy, this.r, this.start, this.sweep, this.width, this.color);
  final double cx, cy, r, start, sweep, width;
  final ArtPaint color;

  @override
  void draw(Canvas canvas, Size size, ArtPalette palette) {
    final s = size.width / 100;
    canvas.drawArc(
      Rect.fromCircle(center: Offset(cx * s, cy * s), radius: r * s),
      start * math.pi / 180,
      sweep * math.pi / 180,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = width * s
        ..strokeCap = StrokeCap.round
        ..color = palette.colorOf(color),
    );
  }
}

ArtOp circle(
  double cx,
  double cy,
  double r, {
  ArtPaint fill = ArtPaint.none,
  ArtPaint stroke = ArtPaint.ink,
}) => _CircleOp(cx, cy, r, fill, stroke);

ArtOp box(
  double x,
  double y,
  double w,
  double h,
  double rad, {
  ArtPaint fill = ArtPaint.none,
  ArtPaint stroke = ArtPaint.ink,
}) => _BoxOp(x, y, w, h, rad, fill, stroke);

ArtOp line(
  List<double> pts, {
  double width = kArtStroke,
  ArtPaint color = ArtPaint.ink,
  bool close = false,
}) => _LineOp(pts, width, color, close);

ArtOp poly(
  List<double> pts, {
  ArtPaint fill = ArtPaint.none,
  ArtPaint stroke = ArtPaint.ink,
}) => _PolyOp(pts, fill, stroke);

ArtOp arc(
  double cx,
  double cy,
  double r,
  double start,
  double sweep, {
  double width = kArtStroke,
  ArtPaint color = ArtPaint.ink,
}) => _ArcOp(cx, cy, r, start, sweep, width, color);

/// Points along an arc, for a shape that is part disc and part straight edge.
List<double> arcPoints(
  double cx,
  double cy,
  double r,
  double start,
  double sweep,
) {
  final out = <double>[];
  final steps = sweep.abs().ceil();
  for (var i = 0; i <= steps; i++) {
    final a = (start + sweep * i / steps) * math.pi / 180;
    out.add(cx + r * math.cos(a));
    out.add(cy + r * math.sin(a));
  }
  return out;
}

/// A star with [points] points, drawn as a polygon.
List<double> starPoints(
  double cx,
  double cy,
  double outer,
  double inner, {
  int points = 5,
  double rotation = -90,
}) {
  final out = <double>[];
  for (var i = 0; i < points * 2; i++) {
    final r = i.isEven ? outer : inner;
    final a = (rotation + i * 180 / points) * math.pi / 180;
    out.add(cx + r * math.cos(a));
    out.add(cy + r * math.sin(a));
  }
  return out;
}

/// A crescent: the outer circle with a bite taken out of it, as a polygon.
List<double> crescentPoints(
  double cx,
  double cy,
  double r,
  double biteR,
  double biteDx,
  double biteDy,
) {
  final bx = cx + biteDx, by = cy + biteDy;
  bool insideBite(double x, double y) =>
      (x - bx) * (x - bx) + (y - by) * (y - by) < biteR * biteR;
  final outer = <Offset>[];
  final inner = <Offset>[];
  for (var i = 0; i <= 180; i++) {
    final a = i * 2 * math.pi / 180;
    final x = cx + r * math.cos(a), y = cy + r * math.sin(a);
    if (!insideBite(x, y)) outer.add(Offset(x, y));
  }
  for (var i = 0; i <= 180; i++) {
    final a = i * 2 * math.pi / 180;
    final x = bx + biteR * math.cos(a), y = by + biteR * math.sin(a);
    final dx = x - cx, dy = y - cy;
    if (dx * dx + dy * dy < r * r) inner.add(Offset(x, y));
  }
  final points = [...outer, ...inner.reversed];
  return [for (final p in points) ...[p.dx, p.dy]];
}

final Map<String, List<ArtOp>> _artDay = {
  'sun': [
    circle(50, 50, 16, fill: ArtPaint.marigold),
    for (var i = 0; i < 8; i++)
      line([
        50 + 25 * math.cos(i * math.pi / 4),
        50 + 25 * math.sin(i * math.pi / 4),
        50 + 35 * math.cos(i * math.pi / 4),
        50 + 35 * math.sin(i * math.pi / 4),
      ]),
  ],
  'moon': [
    poly(crescentPoints(48, 50, 27, 23, 15, -11), fill: ArtPaint.marigold),
    poly(starPoints(76, 26, 9, 4), fill: ArtPaint.marigold),
  ],
  'star': [poly(starPoints(50, 50, 31, 13), fill: ArtPaint.marigold)],
  'clock': [
    circle(50, 52, 26, fill: ArtPaint.paper),
    line([50, 52, 50, 34]),
    line([50, 52, 63, 58]),
  ],
  'alarm': [
    circle(50, 54, 22, fill: ArtPaint.paper),
    line([50, 54, 50, 40], width: 6),
    line([50, 54, 60, 58], width: 6),
    circle(28, 26, 9, fill: ArtPaint.coral),
    circle(72, 26, 9, fill: ArtPaint.coral),
    line([22, 66, 14, 76], width: 5),
    line([78, 66, 86, 76], width: 5),
  ],
  'calendar': [
    box(20, 26, 60, 56, 8, fill: ArtPaint.paper),
    line([20, 42, 80, 42]),
    line([34, 18, 34, 32]),
    line([66, 18, 66, 32]),
    for (var i = 0; i < 3; i++)
      for (var j = 0; j < 3; j++)
        circle(35 + j * 15, 55 + i * 11, 3, fill: ArtPaint.coral, stroke: ArtPaint.none),
  ],
  'list': [
    box(24, 16, 52, 68, 8, fill: ArtPaint.paper),
    for (var i = 0; i < 3; i++) ...[
      line([36, 34 + i * 17, 44, 40 + i * 17, 56, 26 + i * 17], width: 5, color: ArtPaint.teal),
      line([62, 34 + i * 17, 70, 34 + i * 17], width: 5),
    ],
  ],
  'check': [line([26, 52, 43, 68, 75, 33], width: 11, color: ArtPaint.teal)],
  'bed': [
    line([14, 30, 14, 80], width: 7),
    box(20, 42, 22, 12, 5, fill: ArtPaint.paper),
    box(20, 54, 66, 18, 6, fill: ArtPaint.teal),
    line([14, 72, 88, 72], width: 6),
    line([86, 44, 86, 80], width: 6),
  ],
  'door': [
    box(28, 16, 44, 68, 5, fill: ArtPaint.paper),
    circle(62, 52, 4, fill: ArtPaint.coral, stroke: ArtPaint.none),
  ],
  'key': [
    circle(34, 50, 13, fill: ArtPaint.paper),
    line([46, 50, 78, 50]),
    line([66, 50, 66, 64]),
    line([76, 50, 76, 62]),
  ],
  'home': [
    poly([50, 14, 86, 46, 86, 84, 14, 84, 14, 46], fill: ArtPaint.paper),
    box(40, 56, 20, 28, 3, fill: ArtPaint.teal),
  ],
  'stairs': [
    line([16, 84, 40, 84, 40, 64, 62, 64, 62, 44, 84, 44, 84, 24]),
  ],
  'broom': [
    line([66, 14, 46, 54]),
    poly([24, 54, 66, 54, 74, 84, 16, 84], fill: ArtPaint.marigold),
    line([34, 62, 32, 82], width: 4),
    line([50, 62, 50, 82], width: 4),
    line([64, 62, 68, 82], width: 4),
  ],
  'trash': [
    poly([28, 32, 72, 32, 66, 84, 34, 84], fill: ArtPaint.paper),
    line([20, 32, 80, 32], width: 8),
    line([40, 20, 60, 20], width: 8),
    line([40, 46, 40, 72], width: 4),
    line([52, 46, 52, 72], width: 4),
    line([62, 46, 62, 72], width: 4),
  ],
  'sponge': [
    box(22, 40, 56, 36, 10, fill: ArtPaint.marigold),
    circle(36, 54, 3, fill: ArtPaint.paper, stroke: ArtPaint.none),
    circle(52, 62, 4, fill: ArtPaint.paper, stroke: ArtPaint.none),
    circle(62, 50, 3, fill: ArtPaint.paper, stroke: ArtPaint.none),
  ],
  'washer': [
    box(20, 18, 60, 64, 10, fill: ArtPaint.paper),
    circle(50, 54, 18, fill: ArtPaint.paper),
    arc(50, 54, 18, 200, 140, width: 5, color: ArtPaint.teal),
    circle(34, 30, 3, fill: ArtPaint.coral, stroke: ArtPaint.none),
    circle(46, 30, 3, fill: ArtPaint.coral, stroke: ArtPaint.none),
  ],
  'iron': [
    poly([22, 66, 22, 46, 62, 46, 74, 66], fill: ArtPaint.teal),
    line([16, 68, 82, 68], width: 8),
    arc(46, 30, 14, 200, 140, width: 6, color: ArtPaint.coral),
  ],
  'dishes': [
    circle(34, 56, 22, fill: ArtPaint.paper),
    circle(34, 56, 11),
    box(58, 36, 24, 34, 6, fill: ArtPaint.teal),
  ],
  'plant': [
    poly([34, 58, 66, 58, 62, 86, 38, 86], fill: ArtPaint.coral),
    line([50, 58, 50, 26]),
    poly([50, 40, 30, 26, 34, 44, 50, 40], fill: ArtPaint.teal),
    poly([50, 30, 70, 16, 66, 34, 50, 30], fill: ArtPaint.teal),
  ],
  'watering': [
    poly([30, 44, 62, 44, 66, 80, 26, 80], fill: ArtPaint.teal),
    line([62, 50, 84, 30]),
    arc(84, 30, 10, -40, 120, width: 6),
    circle(84, 44, 3, fill: ArtPaint.teal, stroke: ArtPaint.none),
    circle(88, 56, 3, fill: ArtPaint.teal, stroke: ArtPaint.none),
  ],
  'table': [
    line([14, 46, 86, 46], width: 8),
    line([24, 46, 24, 84]),
    line([76, 46, 76, 84]),
    line([24, 70, 76, 70], width: 5),
  ],
  'chair': [
    box(26, 14, 12, 44, 5, fill: ArtPaint.marigold),
    box(26, 54, 48, 12, 4, fill: ArtPaint.marigold),
    line([34, 66, 34, 86], width: 5),
    line([66, 66, 66, 86], width: 5),
  ],
  'window': [
    box(22, 18, 56, 64, 6, fill: ArtPaint.paper),
    line([50, 18, 50, 82], width: 5),
    line([22, 50, 78, 50], width: 5),
  ],
  'curtains': [
    box(16, 12, 68, 74, 6, fill: ArtPaint.paper),
    poly([20, 16, 44, 16, 40, 82, 24, 82], fill: ArtPaint.coral),
    poly([56, 16, 80, 16, 76, 82, 60, 82], fill: ArtPaint.coral),
  ],
};

final Map<String, List<ArtOp>> _artBody = {
  'towel': [
    box(18, 62, 64, 16, 7, fill: ArtPaint.teal),
    box(22, 46, 56, 14, 6, fill: ArtPaint.marigold),
    box(26, 30, 48, 14, 6, fill: ArtPaint.paper),
    line([34, 37, 66, 37], width: 4, color: ArtPaint.teal),
  ],
  'tap': [
    line([14, 46, 44, 46], width: 9),
    line([44, 46, 44, 68], width: 9),
    circle(28, 46, 6, fill: ArtPaint.coral),
    line([44, 76, 44, 88], width: 5, color: ArtPaint.teal),
  ],
  'shower': [
    line([28, 12, 28, 30, 66, 30], width: 7),
    arc(66, 34, 14, 0, 180, width: 8, color: ArtPaint.teal),
    for (var i = 0; i < 3; i++)
      line([56 + i * 10, 46, 54 + i * 10, 60], width: 4, color: ArtPaint.teal),
    for (var i = 0; i < 3; i++)
      line([56 + i * 10, 66, 54 + i * 10, 78], width: 4, color: ArtPaint.teal),
  ],
  'bath': [
    poly([16, 46, 84, 46, 78, 80, 22, 80], fill: ArtPaint.paper),
    line([14, 46, 86, 46], width: 6),
    arc(30, 30, 10, 180, 180, width: 5, color: ArtPaint.teal),
    circle(52, 26, 5, fill: ArtPaint.teal, stroke: ArtPaint.none),
    circle(68, 30, 4, fill: ArtPaint.teal, stroke: ArtPaint.none),
  ],
  'toilet': [
    poly([30, 20, 70, 20, 66, 40, 34, 40], fill: ArtPaint.paper),
    poly([24, 44, 76, 44, 70, 64, 30, 64], fill: ArtPaint.paper),
    poly([38, 64, 62, 64, 56, 84, 44, 84], fill: ArtPaint.paper),
  ],
  'soap': [
    box(26, 44, 48, 30, 12, fill: ArtPaint.teal),
    circle(66, 30, 7, fill: ArtPaint.paper),
    circle(80, 42, 5, fill: ArtPaint.paper),
    circle(54, 24, 4, fill: ArtPaint.paper),
  ],
  'teeth': [
    box(10, 54, 44, 14, 7, fill: ArtPaint.coral),
    box(52, 42, 34, 30, 8, fill: ArtPaint.paper),
    for (var i = 0; i < 4; i++) line([58 + i * 8, 30, 58 + i * 8, 42], width: 4),
  ],
  'tooth': [
    poly([26, 24, 74, 24, 78, 50, 68, 82, 54, 58, 50, 66, 46, 58, 32, 82, 22, 50],
        fill: ArtPaint.paper),
  ],
  'comb': [
    box(22, 30, 56, 14, 6, fill: ArtPaint.teal),
    for (var i = 0; i < 6; i++) line([30 + i * 8, 44, 30 + i * 8, 70], width: 5),
  ],
  'hairbrush': [
    box(30, 12, 40, 36, 12, fill: ArtPaint.coral),
    for (var i = 0; i < 3; i++)
      for (var j = 0; j < 4; j++)
        line([38 + j * 8, 50 + i * 8, 38 + j * 8, 56 + i * 8], width: 3.5),
    box(43, 74, 14, 18, 5, fill: ArtPaint.marigold),
  ],
  'mirror': [
    circle(50, 42, 24, fill: ArtPaint.paper),
    arc(40, 32, 12, 180, 90, width: 5, color: ArtPaint.teal),
    box(43, 64, 14, 22, 6, fill: ArtPaint.coral),
  ],
  'nail': [
    poly([16, 44, 34, 34, 40, 44, 26, 58], fill: ArtPaint.paper),
    line([28, 40, 66, 22], width: 8),
    line([34, 56, 74, 34], width: 8),
    circle(70, 26, 5, fill: ArtPaint.coral, stroke: ArtPaint.none),
  ],
  'hands': [
    poly([18, 76, 18, 46, 26, 44, 30, 58, 30, 30, 38, 28, 40, 56, 44, 30, 52, 30, 52, 58, 56, 38, 62, 40, 58, 66, 50, 84, 26, 84],
        fill: ArtPaint.paper),
    poly([82, 76, 82, 46, 74, 44, 70, 58, 70, 30, 62, 28, 60, 56, 56, 30, 48, 30, 48, 58, 44, 38, 38, 40, 42, 66, 50, 84, 74, 84],
        fill: ArtPaint.paper),
  ],
  'drop': [
    poly([50, 14, 72, 48, 68, 72, 50, 84, 32, 72, 28, 48], fill: ArtPaint.teal),
  ],
  'lotion': [
    box(34, 34, 32, 52, 8, fill: ArtPaint.paper),
    box(44, 16, 12, 18, 4, fill: ArtPaint.coral),
    line([56, 22, 70, 22], width: 6),
    line([38, 56, 62, 56], width: 4, color: ArtPaint.teal),
  ],
  'spray': [
    box(34, 36, 30, 50, 8, fill: ArtPaint.teal),
    box(44, 20, 14, 16, 4, fill: ArtPaint.coral),
    for (var i = 0; i < 3; i++)
      circle(72 + i * 7, 22 + i * 8, 3, fill: ArtPaint.marigold, stroke: ArtPaint.none),
  ],
  'sock': [
    box(34, 14, 30, 12, 4, fill: ArtPaint.marigold),
    poly([34, 26, 64, 26, 64, 54, 82, 62, 84, 80, 58, 82, 34, 68], fill: ArtPaint.coral),
  ],
  'shoe': [
    poly([18, 74, 22, 54, 44, 50, 56, 62, 82, 68, 84, 78], fill: ArtPaint.coral),
    line([16, 78, 86, 78], width: 6),
    line([40, 60, 54, 66], width: 4, color: ArtPaint.paper),
  ],
  'shirt': [
    poly([34, 22, 44, 18, 50, 26, 56, 18, 66, 22, 78, 34, 70, 44, 66, 38, 66, 82, 34, 82, 34, 38, 30, 44, 22, 34],
        fill: ArtPaint.coral),
  ],
  'trousers': [
    box(26, 16, 48, 14, 4, fill: ArtPaint.teal),
    box(28, 30, 18, 56, 6, fill: ArtPaint.teal),
    box(54, 30, 18, 56, 6, fill: ArtPaint.teal),
    line([50, 30, 50, 40], width: 4),
  ],
  'coat': [
    poly([32, 20, 46, 16, 50, 28, 54, 16, 68, 20, 80, 36, 70, 46, 66, 40, 66, 84, 34, 84, 34, 40, 30, 46, 20, 36],
        fill: ArtPaint.teal),
    line([50, 34, 50, 82], width: 4, color: ArtPaint.paper),
  ],
  'hat': [
    poly([...arcPoints(50, 58, 22, 180, 180), 28, 58], fill: ArtPaint.coral),
    line([18, 58, 82, 58], width: 9),
    circle(50, 24, 4, fill: ArtPaint.marigold, stroke: ArtPaint.none),
  ],
  'glove': [
    poly([32, 84, 28, 52, 36, 48, 42, 62, 42, 28, 50, 26, 52, 58, 56, 26, 64, 28, 62, 58, 68, 44, 76, 48, 72, 74, 64, 84],
        fill: ArtPaint.teal),
  ],
  'scarf': [
    circle(50, 36, 20, stroke: ArtPaint.marigold),
    line([50, 36, 50, 36], width: 10, color: ArtPaint.marigold),
    box(42, 48, 16, 32, 6, fill: ArtPaint.marigold),
    for (var i = 0; i < 3; i++) line([44 + i * 6, 80, 44 + i * 6, 90], width: 4),
  ],
  'bag': [
    box(22, 30, 56, 52, 12, fill: ArtPaint.teal),
    arc(50, 30, 14, 180, 180, width: 6),
    line([36, 44, 36, 78], width: 4, color: ArtPaint.paper),
    line([64, 44, 64, 78], width: 4, color: ArtPaint.paper),
    box(40, 54, 20, 16, 5, fill: ArtPaint.paper),
  ],
  'basket': [
    poly([20, 40, 80, 40, 72, 82, 28, 82], fill: ArtPaint.marigold),
    line([34, 40, 40, 82], width: 4, color: ArtPaint.paper),
    line([50, 40, 50, 82], width: 4, color: ArtPaint.paper),
    line([66, 40, 60, 82], width: 4, color: ArtPaint.paper),
    arc(50, 40, 20, 180, 180, width: 6),
  ],
  'buttons': [
    poly([30, 24, 42, 14, 50, 26, 58, 14, 70, 24, 70, 84, 30, 84], fill: ArtPaint.paper),
    line([50, 28, 50, 80], width: 4),
    for (var i = 0; i < 3; i++)
      circle(50, 42 + i * 14, 4, fill: ArtPaint.coral, stroke: ArtPaint.none),
  ],
  'glasses': [
    circle(34, 50, 16, fill: ArtPaint.paper),
    circle(66, 50, 16, fill: ArtPaint.paper),
    line([50, 48, 50, 48], width: 6),
    line([18, 44, 10, 38], width: 5),
    line([82, 44, 90, 38], width: 5),
  ],
  'mask': [
    poly([24, 34, 76, 34, 72, 62, 50, 76, 28, 62], fill: ArtPaint.paper),
    arc(24, 34, 10, 120, 90, width: 5),
    arc(76, 34, 10, 330, 90, width: 5),
    line([32, 46, 68, 46], width: 4, color: ArtPaint.teal),
    line([34, 56, 66, 56], width: 4, color: ArtPaint.teal),
  ],
  'tissue': [
    box(24, 40, 52, 40, 8, fill: ArtPaint.teal),
    poly([40, 40, 44, 18, 62, 26, 60, 40], fill: ArtPaint.paper),
    line([36, 52, 64, 52], width: 4, color: ArtPaint.paper),
  ],
};

final Map<String, List<ArtOp>> _artFood = {
  'plate': [
    circle(50, 52, 30, fill: ArtPaint.paper),
    circle(50, 52, 17),
  ],
  'spoon': [
    circle(50, 28, 14, fill: ArtPaint.teal),
    line([50, 40, 50, 86], width: 10),
  ],
  'fork': [
    line([50, 42, 50, 86], width: 9),
    for (var i = 0; i < 4; i++) line([36 + i * 9, 22, 36 + i * 9, 42], width: 4),
    line([34, 42, 66, 42], width: 5),
  ],
  'cup': [
    poly([30, 32, 70, 32, 64, 82, 36, 82], fill: ArtPaint.paper),
    arc(74, 50, 12, -80, 160, width: 6),
  ],
  'bowl': [
    poly([18, 44, 82, 44, 74, 74, 26, 74], fill: ArtPaint.paper),
    line([14, 44, 86, 44], width: 6),
    circle(38, 32, 7, fill: ArtPaint.coral, stroke: ArtPaint.none),
    circle(58, 30, 8, fill: ArtPaint.marigold, stroke: ArtPaint.none),
  ],
  'bottle': [
    box(36, 30, 28, 56, 10, fill: ArtPaint.teal),
    box(43, 14, 14, 16, 4, fill: ArtPaint.marigold),
    line([38, 52, 62, 52], width: 4, color: ArtPaint.paper),
  ],
  'apple': [
    circle(50, 58, 24, fill: ArtPaint.coral),
    line([50, 34, 50, 22]),
    poly([50, 30, 66, 18, 66, 30, 50, 30], fill: ArtPaint.teal),
  ],
  'banana': [
    poly([24, 28, 38, 24, 58, 40, 70, 58, 68, 76, 54, 74, 34, 56], fill: ArtPaint.marigold),
  ],
  'sandwich': [
    box(18, 26, 64, 12, 4, fill: ArtPaint.marigold),
    box(18, 40, 64, 10, 3, fill: ArtPaint.teal),
    box(18, 52, 64, 10, 3, fill: ArtPaint.coral),
    box(18, 64, 64, 12, 4, fill: ArtPaint.marigold),
  ],
  'egg': [
    circle(50, 54, 24, fill: ArtPaint.paper),
    circle(50, 54, 10, fill: ArtPaint.marigold, stroke: ArtPaint.none),
  ],
  'milk': [
    poly([34, 26, 50, 14, 66, 26, 66, 84, 34, 84], fill: ArtPaint.paper),
    line([34, 26, 66, 26], width: 5),
    line([36, 46, 64, 46], width: 5, color: ArtPaint.teal),
  ],
  'biscuit': [
    circle(50, 50, 26, fill: ArtPaint.marigold),
    circle(42, 42, 3.5, fill: ArtPaint.paper, stroke: ArtPaint.none),
    circle(58, 46, 3.5, fill: ArtPaint.paper, stroke: ArtPaint.none),
    circle(48, 60, 3.5, fill: ArtPaint.paper, stroke: ArtPaint.none),
    circle(62, 60, 3.5, fill: ArtPaint.paper, stroke: ArtPaint.none),
  ],
  'fruit': [
    circle(40, 58, 18, fill: ArtPaint.coral),
    circle(62, 54, 15, fill: ArtPaint.marigold),
    line([40, 40, 44, 26]),
    poly([44, 28, 62, 20, 60, 34, 44, 28], fill: ArtPaint.teal),
  ],
  'vegetable': [
    poly([50, 88, 34, 56, 42, 26, 58, 26, 66, 56], fill: ArtPaint.coral),
    line([44, 22, 34, 10], width: 5, color: ArtPaint.teal),
    line([50, 20, 50, 8], width: 5, color: ArtPaint.teal),
    line([56, 22, 66, 10], width: 5, color: ArtPaint.teal),
  ],
  'chicken': [
    circle(46, 52, 20, fill: ArtPaint.marigold),
    poly([62, 40, 80, 26, 84, 34, 68, 52], fill: ArtPaint.paper),
    line([70, 34, 78, 42], width: 4),
  ],
  'rice': [
    poly([18, 46, 82, 46, 74, 80, 26, 80], fill: ArtPaint.paper),
    poly([...arcPoints(50, 46, 26, 180, 180), 24, 46], fill: ArtPaint.paper),
    line([14, 46, 86, 46], width: 6),
    line([30, 40, 36, 32], width: 4, color: ArtPaint.teal),
    line([50, 36, 50, 26], width: 4, color: ArtPaint.teal),
    line([68, 40, 62, 32], width: 4, color: ArtPaint.teal),
  ],
};

final Map<String, List<ArtOp>> _artSchool = {
  'book': [
    poly([50, 26, 20, 20, 20, 74, 50, 80], fill: ArtPaint.paper),
    poly([50, 26, 80, 20, 80, 74, 50, 80], fill: ArtPaint.paper),
    line([50, 26, 50, 80], width: 5),
    line([26, 34, 44, 38], width: 3.5, color: ArtPaint.coral),
    line([26, 44, 44, 48], width: 3.5, color: ArtPaint.coral),
    line([56, 38, 74, 34], width: 3.5, color: ArtPaint.coral),
  ],
  'pencil': [
    poly([30, 70, 60, 14, 74, 20, 44, 76], fill: ArtPaint.marigold),
    poly([30, 70, 44, 76, 26, 84], fill: ArtPaint.paper),
    line([60, 14, 74, 20], width: 5),
  ],
  'crayon': [
    poly([36, 24, 64, 24, 64, 70, 50, 84, 36, 70], fill: ArtPaint.coral),
    line([36, 40, 64, 40], width: 4, color: ArtPaint.paper),
  ],
  'scissors': [
    circle(34, 70, 11, fill: ArtPaint.paper),
    circle(66, 70, 11, fill: ArtPaint.paper),
    line([40, 62, 70, 20], width: 6),
    line([60, 62, 30, 20], width: 6),
  ],
  'glue': [
    box(34, 34, 32, 50, 8, fill: ArtPaint.marigold),
    box(44, 18, 12, 16, 4, fill: ArtPaint.coral),
    line([38, 54, 62, 54], width: 4, color: ArtPaint.paper),
  ],
  'paper': [
    box(28, 16, 44, 68, 6, fill: ArtPaint.paper),
    line([36, 34, 64, 34], width: 4, color: ArtPaint.teal),
    line([36, 48, 64, 48], width: 4, color: ArtPaint.teal),
    line([36, 62, 54, 62], width: 4, color: ArtPaint.teal),
  ],
  'paint': [
    line([34, 78, 56, 30], width: 8),
    poly([52, 30, 66, 14, 74, 26, 62, 40], fill: ArtPaint.coral),
    circle(72, 60, 8, fill: ArtPaint.marigold, stroke: ArtPaint.none),
    circle(84, 44, 5, fill: ArtPaint.teal, stroke: ArtPaint.none),
  ],
  'easel': [
    line([30, 84, 50, 24, 70, 84]),
    line([34, 62, 66, 62], width: 6),
    box(32, 26, 36, 32, 4, fill: ArtPaint.paper),
  ],
  'tablet': [
    box(24, 16, 52, 68, 8, fill: ArtPaint.paper),
    box(30, 24, 40, 52, 4, fill: ArtPaint.teal),
  ],
  'tv': [
    box(18, 22, 64, 44, 6, fill: ArtPaint.paper),
    line([50, 66, 50, 76], width: 6),
    line([34, 82, 66, 82], width: 6),
  ],
  'phone': [
    box(34, 12, 32, 76, 8, fill: ArtPaint.paper),
    line([44, 78, 56, 78], width: 4),
  ],
  'headphones': [
    arc(50, 52, 26, 180, 180, width: 8, color: ArtPaint.teal),
    box(18, 50, 14, 26, 6, fill: ArtPaint.coral),
    box(68, 50, 14, 26, 6, fill: ArtPaint.coral),
  ],
  'music': [
    line([40, 70, 40, 30, 72, 22, 72, 62], width: 5),
    circle(32, 70, 9, fill: ArtPaint.coral),
    circle(64, 62, 9, fill: ArtPaint.coral),
  ],
  'blocks': [
    box(20, 50, 28, 28, 5, fill: ArtPaint.coral),
    box(52, 50, 28, 28, 5, fill: ArtPaint.teal),
    box(36, 18, 28, 28, 5, fill: ArtPaint.marigold),
  ],
  'ball': [
    circle(50, 50, 28, fill: ArtPaint.paper),
    poly(starPoints(50, 50, 14, 7), fill: ArtPaint.teal),
    for (var i = 0; i < 5; i++)
      line([50 + 12 * math.cos(i * 1.2566 - 1.57), 50 + 12 * math.sin(i * 1.2566 - 1.57),
            50 + 26 * math.cos(i * 1.2566 - 1.57), 50 + 26 * math.sin(i * 1.2566 - 1.57)],
          width: 5),
  ],
  'puzzle': [
    box(22, 22, 26, 26, 5, fill: ArtPaint.teal),
    box(52, 22, 26, 26, 5, fill: ArtPaint.marigold),
    box(22, 52, 26, 26, 5, fill: ArtPaint.coral),
    box(52, 52, 26, 26, 5, fill: ArtPaint.teal),
  ],
  'teddy': [
    circle(50, 34, 16, fill: ArtPaint.marigold),
    circle(34, 22, 8, fill: ArtPaint.marigold),
    circle(66, 22, 8, fill: ArtPaint.marigold),
    circle(50, 66, 20, fill: ArtPaint.marigold),
    circle(44, 32, 3, fill: ArtPaint.ink, stroke: ArtPaint.none),
    circle(56, 32, 3, fill: ArtPaint.ink, stroke: ArtPaint.none),
  ],
  'desk': [
    line([14, 44, 86, 44], width: 8),
    line([22, 44, 22, 84]),
    line([62, 44, 62, 84]),
    box(66, 50, 18, 26, 4, fill: ArtPaint.paper),
  ],
  'homework': [
    box(26, 16, 48, 64, 6, fill: ArtPaint.paper),
    line([34, 34, 60, 34], width: 4, color: ArtPaint.teal),
    line([34, 48, 60, 48], width: 4, color: ArtPaint.teal),
    line([62, 74, 78, 58], width: 7, color: ArtPaint.coral),
  ],
};

final Map<String, List<ArtOp>> _artCare = {
  'doctor': [
    circle(50, 50, 28, fill: ArtPaint.paper),
    line([50, 32, 50, 68], width: 10, color: ArtPaint.coral),
    line([32, 50, 68, 50], width: 10, color: ArtPaint.coral),
  ],
  'pill': [
    poly([26, 66, 66, 26, 78, 38, 38, 78], fill: ArtPaint.coral),
    line([46, 46, 58, 58], width: 5),
  ],
  'medicine': [
    box(34, 30, 32, 54, 8, fill: ArtPaint.paper),
    box(44, 16, 12, 14, 4, fill: ArtPaint.coral),
    line([40, 52, 60, 52], width: 6, color: ArtPaint.teal),
    line([50, 42, 50, 62], width: 6, color: ArtPaint.teal),
  ],
  'thermometer': [
    line([50, 22, 50, 62], width: 10),
    circle(50, 74, 12, fill: ArtPaint.coral),
    line([50, 44, 50, 60], width: 5, color: ArtPaint.coral),
  ],
  'plaster': [
    box(20, 40, 60, 22, 11, fill: ArtPaint.marigold),
    box(40, 40, 20, 22, 4, fill: ArtPaint.paper),
    circle(50, 51, 3, fill: ArtPaint.coral, stroke: ArtPaint.none),
  ],
  'hospital': [
    box(18, 26, 64, 58, 6, fill: ArtPaint.paper),
    line([50, 40, 50, 66], width: 9, color: ArtPaint.coral),
    line([38, 53, 62, 53], width: 9, color: ArtPaint.coral),
    line([18, 84, 82, 84], width: 6),
  ],
  'syringe': [
    box(43, 26, 14, 38, 4, fill: ArtPaint.paper),
    box(43, 44, 14, 18, 3, fill: ArtPaint.teal),
    box(46, 16, 8, 10, 2, fill: ArtPaint.coral),
    line([50, 64, 50, 86], width: 4),
    line([32, 34, 40, 34], width: 4),
    line([32, 44, 40, 44], width: 4),
    line([32, 54, 40, 54], width: 4),
  ],
  'ear': [
    arc(50, 50, 26, 300, 210, width: 11),
    arc(48, 48, 12, 320, 160, width: 6, color: ArtPaint.coral),
  ],
  'eye': [
    poly([14, 50, 32, 32, 50, 28, 68, 32, 86, 50, 68, 68, 50, 72, 32, 68], fill: ArtPaint.paper),
    circle(50, 50, 12, fill: ArtPaint.teal),
    circle(50, 50, 5, fill: ArtPaint.paper, stroke: ArtPaint.none),
  ],
  'face': [
    circle(50, 50, 28, fill: ArtPaint.marigold),
    circle(40, 42, 4, fill: ArtPaint.ink, stroke: ArtPaint.none),
    circle(60, 42, 4, fill: ArtPaint.ink, stroke: ArtPaint.none),
    arc(50, 52, 14, 20, 140, width: 5),
  ],
  'face-sad': [
    circle(50, 50, 28, fill: ArtPaint.teal),
    circle(40, 42, 4, fill: ArtPaint.ink, stroke: ArtPaint.none),
    circle(60, 42, 4, fill: ArtPaint.ink, stroke: ArtPaint.none),
    arc(50, 68, 14, 200, 140, width: 5),
  ],
  'face-angry': [
    circle(50, 50, 28, fill: ArtPaint.coral),
    line([32, 34, 46, 40], width: 5),
    line([68, 34, 54, 40], width: 5),
    circle(40, 46, 4, fill: ArtPaint.ink, stroke: ArtPaint.none),
    circle(60, 46, 4, fill: ArtPaint.ink, stroke: ArtPaint.none),
    line([40, 68, 60, 68], width: 5),
  ],
  'face-scared': [
    circle(50, 50, 28, fill: ArtPaint.paper),
    circle(40, 42, 6, fill: ArtPaint.ink, stroke: ArtPaint.none),
    circle(60, 42, 6, fill: ArtPaint.ink, stroke: ArtPaint.none),
    circle(50, 66, 6, fill: ArtPaint.ink, stroke: ArtPaint.none),
  ],
  'face-tired': [
    circle(50, 50, 28, fill: ArtPaint.paper),
    line([32, 44, 46, 44], width: 5),
    line([54, 44, 68, 44], width: 5),
    line([40, 66, 60, 66], width: 5),
  ],
  'face-calm': [
    circle(50, 50, 28, fill: ArtPaint.teal),
    arc(40, 44, 7, 20, 140, width: 5),
    arc(60, 44, 7, 20, 140, width: 5),
    arc(50, 54, 12, 30, 120, width: 5),
  ],
  'heart': [
    poly([50, 80, 20, 50, 18, 34, 30, 22, 44, 26, 50, 36, 56, 26, 70, 22, 82, 34, 80, 50],
        fill: ArtPaint.coral),
  ],
  'hug': [
    poly([18, 84, 24, 50, 40, 50, 44, 84], fill: ArtPaint.teal),
    poly([56, 84, 60, 50, 76, 50, 82, 84], fill: ArtPaint.marigold),
    circle(34, 34, 12, fill: ArtPaint.teal),
    circle(66, 34, 12, fill: ArtPaint.marigold),
    line([42, 60, 58, 60], width: 7, color: ArtPaint.coral),
  ],
  'family': [
    circle(30, 32, 12, fill: ArtPaint.marigold),
    circle(70, 32, 12, fill: ArtPaint.teal),
    circle(50, 56, 9, fill: ArtPaint.coral),
    poly([16, 84, 22, 50, 38, 50, 44, 84], fill: ArtPaint.marigold),
    poly([56, 84, 62, 50, 78, 50, 84, 84], fill: ArtPaint.teal),
    poly([40, 84, 44, 68, 56, 68, 60, 84], fill: ArtPaint.coral),
  ],
  'talk': [
    poly([16, 26, 58, 26, 58, 56, 32, 56, 20, 68, 22, 56, 16, 56], fill: ArtPaint.paper),
    poly([46, 44, 84, 44, 84, 70, 74, 70, 76, 80, 64, 70, 46, 70], fill: ArtPaint.teal),
  ],
  'help': [
    poly([34, 84, 30, 50, 38, 46, 44, 62, 44, 26, 52, 24, 54, 56, 58, 24, 66, 26, 66, 56, 70, 34, 78, 38, 74, 62, 66, 84],
        fill: ArtPaint.paper),
    poly(starPoints(76, 20, 10, 4), fill: ArtPaint.marigold),
  ],
  'share': [
    circle(30, 50, 9, fill: ArtPaint.teal),
    circle(70, 30, 9, fill: ArtPaint.coral),
    circle(70, 70, 9, fill: ArtPaint.marigold),
    line([38, 46, 62, 34], width: 5),
    line([38, 54, 62, 66], width: 5),
  ],
  'thank': [
    poly([36, 84, 32, 52, 40, 48, 46, 64, 46, 28, 54, 26, 56, 58, 60, 26, 68, 28, 68, 58, 72, 36, 80, 40, 76, 64, 68, 84],
        fill: ArtPaint.paper),
    poly(arcPoints(70, 24, 9, 0, 180), fill: ArtPaint.coral, stroke: ArtPaint.none),
  ],
  'pray': [
    poly([24, 24, 76, 24, 80, 84, 20, 84], fill: ArtPaint.teal),
    arc(50, 62, 16, 180, 180, width: 5, color: ArtPaint.paper),
    line([50, 62, 50, 78], width: 4, color: ArtPaint.paper),
  ],
  'quran': [
    poly([50, 28, 22, 22, 22, 70, 50, 76], fill: ArtPaint.paper),
    poly([50, 28, 78, 22, 78, 70, 50, 76], fill: ArtPaint.paper),
    poly(starPoints(50, 34, 7, 3), fill: ArtPaint.marigold),
  ],
  'quiet': [
    circle(44, 50, 24, fill: ArtPaint.marigold),
    circle(36, 44, 3.5, fill: ArtPaint.ink, stroke: ArtPaint.none),
    circle(52, 44, 3.5, fill: ArtPaint.ink, stroke: ArtPaint.none),
    line([34, 64, 54, 64], width: 4),
    line([70, 30, 70, 70], width: 7, color: ArtPaint.coral),
  ],
  'listen': [
    poly([58, 22, 40, 30, 34, 48, 40, 66, 52, 74, 54, 84, 44, 82, 38, 76], fill: ArtPaint.paper),
    for (var i = 0; i < 3; i++)
      arc(66, 50, 10 + i * 8, -60, 120, width: 4, color: ArtPaint.coral),
  ],
};

final Map<String, List<ArtOp>> _artOut = {
  'car': [
    poly([12, 62, 18, 44, 34, 44, 44, 30, 68, 30, 78, 44, 88, 48, 88, 62], fill: ArtPaint.coral),
    circle(30, 66, 9, fill: ArtPaint.paper),
    circle(70, 66, 9, fill: ArtPaint.paper),
    line([12, 62, 88, 62], width: 5),
  ],
  'bus': [
    box(12, 22, 76, 50, 8, fill: ArtPaint.marigold),
    line([24, 34, 40, 34], width: 8, color: ArtPaint.paper),
    line([48, 34, 64, 34], width: 8, color: ArtPaint.paper),
    line([72, 34, 82, 34], width: 8, color: ArtPaint.paper),
    circle(30, 76, 8, fill: ArtPaint.paper),
    circle(70, 76, 8, fill: ArtPaint.paper),
  ],
  'bike': [
    circle(28, 64, 16),
    circle(74, 64, 16),
    line([28, 64, 44, 40, 60, 40, 74, 64]),
    line([44, 40, 36, 40], width: 5),
    line([60, 40, 66, 32, 56, 30], width: 5),
  ],
  'walk': [
    circle(50, 22, 10, fill: ArtPaint.teal),
    line([50, 34, 50, 58], width: 8, color: ArtPaint.teal),
    line([50, 58, 38, 82], width: 8, color: ArtPaint.teal),
    line([50, 58, 62, 82], width: 8, color: ArtPaint.teal),
    line([36, 42, 64, 46], width: 7, color: ArtPaint.coral),
  ],
  'traffic': [
    box(36, 12, 28, 76, 10, fill: ArtPaint.paper),
    circle(50, 28, 8, fill: ArtPaint.coral),
    circle(50, 50, 8, fill: ArtPaint.marigold),
    circle(50, 72, 8, fill: ArtPaint.teal),
  ],
  'tree': [
    box(43, 52, 14, 34, 3, fill: ArtPaint.marigold),
    circle(50, 32, 21, fill: ArtPaint.teal),
    circle(34, 44, 13, fill: ArtPaint.teal),
    circle(66, 44, 13, fill: ArtPaint.teal),
  ],
  'shop': [
    poly([14, 40, 86, 40, 86, 84, 14, 84], fill: ArtPaint.paper),
    poly([14, 40, 24, 20, 76, 20, 86, 40], fill: ArtPaint.coral),
    line([36, 40, 36, 84], width: 4),
    line([64, 40, 64, 84], width: 4),
  ],
  'cart': [
    line([14, 24, 28, 24, 38, 64, 78, 64, 84, 34, 30, 34], width: 6),
    circle(42, 76, 7, fill: ArtPaint.teal),
    circle(74, 76, 7, fill: ArtPaint.teal),
  ],
  'money': [
    box(16, 32, 68, 40, 6, fill: ArtPaint.teal),
    circle(50, 52, 12, fill: ArtPaint.paper),
    line([50, 44, 50, 60], width: 4, color: ArtPaint.teal),
  ],
  'ticket': [
    box(14, 36, 72, 32, 6, fill: ArtPaint.marigold),
    line([60, 36, 60, 68], width: 4, color: ArtPaint.paper),
    line([68, 44, 80, 44], width: 3.5, color: ArtPaint.paper),
    line([68, 54, 78, 54], width: 3.5, color: ArtPaint.paper),
  ],
  'map': [
    poly([16, 24, 38, 32, 62, 22, 84, 30, 84, 76, 62, 68, 38, 78, 16, 70], fill: ArtPaint.paper),
    line([38, 32, 38, 78], width: 4),
    line([62, 22, 62, 68], width: 4),
    circle(50, 50, 6, fill: ArtPaint.coral, stroke: ArtPaint.none),
  ],
  'umbrella': [
    arc(50, 50, 30, 180, 180, width: 7, color: ArtPaint.coral),
    line([20, 50, 80, 50], width: 6),
    line([50, 50, 50, 76, 60, 76], width: 6),
  ],
  'cloud': [
    circle(38, 50, 16, fill: ArtPaint.paper),
    circle(58, 44, 20, fill: ArtPaint.paper),
    circle(72, 56, 13, fill: ArtPaint.paper),
    line([24, 66, 76, 66], width: 6),
  ],
  'rain': [
    circle(38, 40, 14, fill: ArtPaint.paper),
    circle(58, 34, 17, fill: ArtPaint.paper),
    circle(70, 46, 11, fill: ArtPaint.paper),
    for (var i = 0; i < 3; i++)
      line([34 + i * 14, 60, 30 + i * 14, 78], width: 5, color: ArtPaint.teal),
  ],
  'plane': [
    poly([14, 56, 44, 50, 74, 18, 84, 24, 62, 54, 86, 60, 86, 70, 54, 66, 34, 84, 26, 82, 36, 62, 16, 64],
        fill: ArtPaint.paper),
  ],
  'stroller': [
    arc(46, 46, 24, 180, 180, width: 8, color: ArtPaint.teal),
    box(30, 46, 40, 22, 6, fill: ArtPaint.paper),
    line([70, 40, 86, 30], width: 5),
    circle(36, 74, 8, fill: ArtPaint.paper),
    circle(62, 74, 8, fill: ArtPaint.paper),
  ],
  'gate': [
    line([16, 84, 16, 40, 50, 16, 84, 40, 84, 84], width: 7),
    line([16, 56, 84, 56], width: 5),
    line([34, 56, 34, 84], width: 4),
    line([66, 56, 66, 84], width: 4),
  ],
  'seat': [
    box(28, 14, 36, 42, 10, fill: ArtPaint.paper),
    poly([24, 56, 76, 56, 76, 80, 24, 80], fill: ArtPaint.teal),
    line([34, 22, 58, 52], width: 5, color: ArtPaint.coral),
  ],
  'gift': [
    box(20, 42, 60, 42, 6, fill: ArtPaint.coral),
    line([50, 42, 50, 84], width: 6, color: ArtPaint.paper),
    line([20, 56, 80, 56], width: 6, color: ArtPaint.paper),
    circle(38, 30, 9, fill: ArtPaint.marigold),
    circle(62, 30, 9, fill: ArtPaint.marigold),
  ],
  'balloon': [
    circle(50, 38, 24, fill: ArtPaint.coral),
    poly([50, 62, 44, 70, 56, 70], fill: ArtPaint.coral),
    line([50, 70, 46, 84, 54, 90], width: 4),
  ],
  'cake': [
    box(22, 50, 56, 30, 6, fill: ArtPaint.marigold),
    line([22, 58, 78, 58], width: 5, color: ArtPaint.paper),
    line([50, 50, 50, 32], width: 5, color: ArtPaint.coral),
    circle(50, 28, 5, fill: ArtPaint.marigold),
  ],
  'camera': [
    box(16, 34, 68, 44, 8, fill: ArtPaint.paper),
    circle(50, 56, 14, fill: ArtPaint.teal),
    box(34, 22, 22, 12, 4, fill: ArtPaint.coral),
  ],
  'bubble': [
    circle(38, 40, 18, fill: ArtPaint.paper),
    circle(66, 52, 13, fill: ArtPaint.paper),
    circle(52, 72, 9, fill: ArtPaint.paper),
    circle(72, 26, 7, fill: ArtPaint.paper),
  ],
  'wind': [
    line([22, 40, 62, 40, 70, 32, 62, 24], width: 6, color: ArtPaint.teal),
    line([18, 54, 70, 54, 80, 62, 72, 70], width: 6, color: ArtPaint.teal),
    line([26, 68, 56, 68], width: 6, color: ArtPaint.teal),
  ],
  'play': [
    poly([34, 24, 78, 50, 34, 76], fill: ArtPaint.teal),
  ],
  'sunset': [
    arc(50, 62, 24, 180, 180, width: 7, color: ArtPaint.marigold),
    line([16, 62, 84, 62], width: 7),
    for (var i = 0; i < 3; i++) line([30 + i * 20, 74, 24 + i * 20, 86], width: 5, color: ArtPaint.marigold),
  ],
  'cat': [
    circle(50, 54, 22, fill: ArtPaint.marigold),
    poly([30, 44, 32, 20, 46, 36], fill: ArtPaint.marigold),
    poly([70, 44, 68, 20, 54, 36], fill: ArtPaint.marigold),
    circle(42, 50, 3.5, fill: ArtPaint.ink, stroke: ArtPaint.none),
    circle(58, 50, 3.5, fill: ArtPaint.ink, stroke: ArtPaint.none),
    line([50, 58, 50, 62], width: 4),
    line([30, 58, 18, 54], width: 3.5),
    line([30, 62, 18, 66], width: 3.5),
    line([70, 58, 82, 54], width: 3.5),
    line([70, 62, 82, 66], width: 3.5),
  ],
  'dog': [
    circle(50, 52, 22, fill: ArtPaint.marigold),
    poly([28, 38, 22, 62, 36, 56], fill: ArtPaint.coral),
    poly([72, 38, 78, 62, 64, 56], fill: ArtPaint.coral),
    circle(43, 48, 3.5, fill: ArtPaint.ink, stroke: ArtPaint.none),
    circle(57, 48, 3.5, fill: ArtPaint.ink, stroke: ArtPaint.none),
    circle(50, 60, 7, fill: ArtPaint.paper),
    circle(50, 58, 3, fill: ArtPaint.ink, stroke: ArtPaint.none),
  ],
};

final Map<String, List<ArtOp>> _artTransitions = {
  'get-up': [
    box(9, 50, 82, 26, 7, fill: ArtPaint.teal),
    line([12, 36, 12, 86], width: 6),
    line([85, 74, 85, 86], width: 6),
    circle(43, 25, 12, fill: ArtPaint.marigold),
    line([43, 39, 43, 54, 62, 59, 63, 71], width: 8),
    line([43, 41, 58, 46, 66, 40], width: 5),
    line([66, 13, 73, 9], width: 4),
    line([73, 25, 83, 25], width: 4),
  ],
  'library-return': [
    box(15, 34, 70, 52, 10, fill: ArtPaint.teal),
    box(36, 12, 28, 47, 5, fill: ArtPaint.marigold),
    line([49, 17, 49, 46], width: 4),
    box(23, 59, 54, 15, 4, fill: ArtPaint.paper),
  ],
  'pool': [
    box(10, 35, 80, 51, 12, fill: ArtPaint.teal),
    arc(30, 40, 13, 180, 180),
    line([17, 38, 17, 58, 43, 58, 43, 39], width: 5),
    line([18, 68, 28, 63, 39, 68, 50, 63, 61, 68, 72, 63, 83, 68],
        width: 5, color: ArtPaint.paper),
  ],
  'change-plan': [
    box(10, 22, 32, 49, 7, fill: ArtPaint.paper),
    box(59, 30, 31, 50, 7, fill: ArtPaint.marigold),
    line([18, 54, 31, 54], width: 5),
    line([30, 37, 71, 37, 61, 27], width: 5),
    line([71, 37, 61, 47], width: 5),
    line([68, 61, 74, 67, 84, 55], width: 4),
  ],
};

final Map<String, List<ArtOp>> _artShapes = {
  ..._artDay,
  ..._artBody,
  ..._artFood,
  ..._artSchool,
  ..._artCare,
  ..._artOut,
  ..._artTransitions,
};

/// Card icon names, and the picture each one shows. Several names mean the
/// same thing, and they all point at one drawing so a routine never shows two
/// slightly different versions of the same object.
const Map<String, String> _aliases = {
  // Day, time and the house
  'wake': 'alarm', 'alarm': 'alarm', 'clock': 'clock', 'timer': 'clock',
  'calendar': 'calendar', 'list': 'list', 'check': 'check',
  'sun': 'sun', 'outside': 'sun', 'lights': 'sun', 'sunset': 'sunset',
  'moon': 'moon', 'sleep': 'moon', 'star': 'star', 'reward': 'star',
  'bed': 'bed', 'bed-tidy': 'bed', 'rest': 'bed', 'nap': 'bed',
  'home': 'home', 'house': 'home', 'door': 'door', 'key': 'key',
  'gate': 'gate', 'stairs': 'stairs', 'corner': 'face-calm',
  'window': 'window', 'curtains': 'curtains', 'curtain': 'curtains',
  'table': 'table', 'chair': 'chair', 'desk': 'desk', 'desk-tidy': 'desk',
  'broom': 'broom', 'tidy': 'broom', 'floor': 'broom', 'sweep': 'broom',
  'trash': 'trash', 'bin': 'trash', 'bin-basket': 'trash',
  'sponge': 'sponge', 'clean': 'sponge', 'washer': 'washer',
  'laundry': 'basket', 'clothes': 'basket', 'basket': 'basket',
  'iron': 'iron', 'dishes': 'dishes', 'wash-up': 'dishes',
  'plant': 'plant', 'watering': 'watering', 'pet': 'cat', 'cat': 'cat',
  'dog': 'dog',
  // Body and self care
  'teeth': 'teeth', 'tooth': 'tooth', 'floss': 'teeth',
  'comb': 'comb', 'brush': 'hairbrush', 'hairbrush': 'hairbrush',
  'mirror': 'mirror', 'nail': 'nail', 'nails': 'nail',
  'soap': 'soap', 'tap': 'tap', 'shower': 'shower', 'bath': 'bath',
  'toilet': 'toilet', 'towel': 'towel', 'lotion': 'lotion',
  'spray': 'spray', 'tissue': 'tissue', 'napkin': 'tissue',
  'mask': 'mask', 'glasses': 'glasses',
  'hand': 'hands', 'hands': 'hands', 'wash': 'hands',
  // Clothes
  'shirt': 'shirt', 'uniform': 'shirt', 'dress': 'shirt',
  'trousers': 'trousers', 'underwear': 'trousers', 'belt': 'trousers',
  'sock': 'sock', 'socks': 'sock', 'shoe': 'shoe', 'shoes': 'shoe',
  'laces': 'shoe', 'shoes-away': 'shoe', 'slippers': 'shoe',
  'coat': 'coat', 'jacket': 'coat', 'coat-hook': 'coat',
  'hat': 'hat', 'glove': 'glove', 'scarf': 'scarf', 'buttons': 'buttons',
  'bag': 'bag', 'bag-out': 'bag', 'school': 'bag', 'pack-away': 'bag',
  'home-again': 'bag', 'folder-open': 'bag', 'homework-folder': 'bag',
  // Food
  'food': 'plate', 'plate': 'plate', 'lunch': 'plate', 'clear': 'plate',
  'snack': 'biscuit', 'chew': 'plate', 'eat': 'plate',
  'spoon': 'spoon', 'fork': 'fork', 'cup': 'cup', 'drink': 'cup',
  'water': 'drop', 'watertap': 'tap', 'bottle': 'bottle',
  'bowl': 'bowl', 'apple': 'apple', 'banana': 'banana',
  'sandwich': 'sandwich', 'egg': 'egg', 'milk': 'milk',
  'biscuit': 'biscuit', 'fruit': 'fruit', 'vegetable': 'vegetable',
  'chicken': 'chicken', 'rice': 'rice',
  // School, play and screens
  'book': 'book', 'books': 'book', 'story': 'book', 'read-story': 'book',
  'listen': 'listen', 'pencil': 'pencil', 'crayon': 'crayon',
  'scissors': 'scissors', 'glue': 'glue', 'paper': 'paper',
  'art': 'paint', 'draw': 'paint', 'paint': 'paint', 'easel': 'easel',
  'homework': 'homework', 'tablet': 'tablet', 'tv': 'tv', 'phone': 'phone',
  'headphones': 'headphones', 'music': 'music',
  'blocks': 'blocks', 'toy': 'blocks', 'toys': 'blocks', 'lego': 'blocks',
  'ball': 'ball', 'puzzle': 'puzzle', 'teddy': 'teddy', 'doll': 'teddy',
  'bubble': 'bubble', 'play': 'play', 'start': 'play',
  // Health
  'doctor': 'doctor', 'pill': 'pill', 'medicine': 'medicine',
  'thermometer': 'thermometer', 'plaster': 'plaster', 'bandage': 'plaster',
  'hospital': 'hospital', 'syringe': 'syringe', 'ear': 'ear', 'eye': 'eye',
  // Feelings and people
  'face': 'face', 'happy': 'face', 'smile': 'face',
  'sad': 'face-sad', 'cry': 'face-sad', 'angry': 'face-angry',
  'scared': 'face-scared', 'tired': 'face-tired', 'calm': 'face-calm',
  'quiet': 'quiet', 'cuddle': 'hug', 'hug': 'hug', 'love': 'heart',
  'heart': 'heart', 'family': 'family', 'help': 'help', 'share': 'share',
  'talk': 'talk', 'greet': 'talk', 'table-talk': 'talk', 'say-feeling': 'talk',
  'thank': 'thank', 'prayer': 'pray', 'dua': 'pray', 'pray': 'pray',
  'quran': 'quran',
  // Out and about
  'car': 'car', 'car-seat': 'car', 'seat': 'seat', 'belt-seat': 'seat',
  'bus': 'bus', 'bike': 'bike', 'walk': 'walk', 'stroller': 'stroller',
  'traffic': 'traffic', 'park': 'tree', 'tree': 'tree', 'shop': 'shop',
  'cart': 'cart', 'money': 'money', 'pay': 'money', 'ticket': 'ticket',
  'map': 'map', 'outings': 'door', 'umbrella': 'umbrella', 'cloud': 'cloud', 'rain': 'rain',
  'plane': 'plane', 'gift': 'gift', 'balloon': 'balloon', 'cake': 'cake',
  'camera': 'camera', 'wind': 'wind', 'breath': 'wind',
  'face-sad': 'face-sad', 'face-angry': 'face-angry',
  'face-scared': 'face-scared', 'face-tired': 'face-tired',
  'face-calm': 'face-calm', 'count': 'list', 'haircut': 'scissors',
  'dentist': 'tooth', 'guest': 'door', 'call': 'phone',
};

/// Every picture the app can draw, in order. The contact sheet and the tests
/// read this, so a drawing can never sit in the file unused and unseen.
List<String> get artKinds => _artShapes.keys.toList()..sort();

/// The picture a card icon shows, or null when no picture is drawn for it.
String? artKind(String icon) =>
    _aliases[icon] ?? (_artShapes.containsKey(icon) ? icon : null);

/// Draws one card picture on its own, with nothing behind it.
class CardArt extends StatelessWidget {
  const CardArt({
    super.key,
    required this.name,
    this.size = 32,
    this.palette,
    this.background,
    this.color,
    this.fallback,
  });

  final String name;
  final double size;

  /// Draws the whole picture in one colour, for a small icon that has to sit
  /// quietly next to text.
  final Color? color;

  /// Shown instead of the picture when no drawing exists for the name.
  final Widget? fallback;

  /// Overrides the theme's drawing colours, for a picture on a coloured panel.
  final ArtPalette? palette;

  /// The colour showing through the picture's "paper" fills. Defaults to the
  /// page colour, so a picture with holes reads on a plain surface.
  final Color? background;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final base = palette ?? ArtPalette.of(context);
    final shape = _artShapes[artKind(name) ?? name];
    if (shape == null && fallback != null) return fallback!;
    final ops = shape ?? _artShapes['star']!;
    final oneColour = color;
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _PicturePainter(
          ops: ops,
          palette: oneColour == null
              ? base.onPaper(background ?? theme.colorScheme.surface)
              : ArtPalette(
                  ink: oneColour,
                  teal: oneColour,
                  coral: oneColour,
                  marigold: oneColour,
                  paper: background ?? theme.colorScheme.surface,
                ),
        ),
      ),
    );
  }
}

/// The app's picture badge: a soft tinted tile with the picture inside it. This
/// is what a card looks like everywhere in the app, at any size.
class PictureBadge extends StatelessWidget {
  const PictureBadge({
    super.key,
    required this.name,
    this.size = 64,
    this.tint,
    this.emphasis = 0,
  });

  final String name;
  final double size;
  final Color? tint;

  /// 0 rests, 1 is the current step: the tint deepens and the tile lifts.
  final double emphasis;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final base = tint ?? theme.colorScheme.secondaryContainer;
    final fill = Color.alphaBlend(
      base.withValues(alpha: 0.55 + 0.35 * emphasis),
      theme.colorScheme.surface,
    );
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: fill,
        borderRadius: BorderRadius.circular(size * 0.32),
        border: Border.all(
          color: theme.colorScheme.onSurface.withValues(alpha: 0.06),
        ),
      ),
      padding: EdgeInsets.all(size * 0.14),
      child: CardArt(name: name, size: size * 0.72, background: fill),
    );
  }
}

class _PicturePainter extends CustomPainter {
  const _PicturePainter({required this.ops, required this.palette});

  final List<ArtOp> ops;
  final ArtPalette palette;

  @override
  void paint(Canvas canvas, Size size) {
    final side = math.min(size.width, size.height);
    for (final op in ops) {
      op.draw(canvas, Size(side, side), palette);
    }
  }

  @override
  bool shouldRepaint(_PicturePainter old) =>
      old.ops != ops || old.palette.ink != palette.ink;
}
