import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

/// Pictures drawn in code, in one style: thick rounded outline, one accent
/// fill, no words inside the drawing, so the same picture reads in Arabic and
/// English and right to left.
///
/// A card's picture shows the thing the step is about: a toothbrush for teeth,
/// a plate for eating, a bag for the school run. Cards whose picture is not
/// drawn yet fall back to the icon font, so nothing ever renders blank.
class CardArt extends StatelessWidget {
  const CardArt({
    super.key,
    required this.name,
    this.size = 30,
    this.color,
    this.fallback,
  });

  final String name;
  final double size;
  final Color? color;
  final Widget? fallback;

  @override
  Widget build(BuildContext context) {
    final paint = pictogram(name);
    if (paint == null) {
      return fallback ?? Icon(Icons.circle_outlined, size: size, color: color);
    }
    final scheme = Theme.of(context).colorScheme;
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _PictogramPainter(
          kind: paint,
          ink: color ?? scheme.onSurface.withValues(alpha: .8),
          accent: scheme.primary,
        ),
      ),
    );
  }
}

/// Card icon names that have a drawn picture, with the names that mean the
/// same thing folded onto them.
const _aliases = <String, String>{
  'food': 'food', 'snack': 'food', 'lunch': 'food', 'chew': 'food',
  'eat': 'food', 'plate': 'plate', 'clear': 'plate', 'wash-up': 'plate',
  'table': 'plate', 'spoon': 'spoon', 'drink': 'cup', 'cup': 'cup',
  'water': 'cup', 'water-bottle': 'cup', 'watertap': 'cup', 'hand': 'hands',
  'hands': 'hands', 'wash': 'hands', 'soap': 'hands', 'book': 'book',
  'books': 'book', 'story': 'book', 'read-story': 'book', 'read-task': 'book',
  'listen': 'book', 'bag': 'bag', 'bag-out': 'bag', 'homework-folder': 'bag',
  'folder-open': 'bag', 'pack-away': 'bag', 'school': 'bag', 'sun': 'sun',
  'wake': 'sun', 'curtains': 'sun', 'outside': 'sun', 'park': 'sun',
  'moon': 'moon', 'sleep': 'moon', 'bed': 'bed', 'bed-tidy': 'bed',
  'rest': 'bed', 'shirt': 'shirt', 'uniform': 'shirt', 'jacket': 'shirt',
  'dress': 'shirt', 'teeth': 'teeth', 'tooth': 'teeth', 'floss': 'teeth',
  'tidy': 'broom', 'broom': 'broom', 'bin': 'broom', 'floor': 'broom',
  'toys': 'broom', 'clothes': 'broom', 'clock': 'clock', 'calendar': 'clock',
  'break': 'clock', 'car': 'car', 'bus': 'car', 'car-seat': 'car',
  'belt': 'car', 'bike': 'car', 'towel': 'towel', 'bath': 'towel',
  'shower': 'towel', 'toilet': 'toilet', 'shoe': 'shoe', 'shoes': 'shoe',
  'shoes-on': 'shoe', 'laces': 'shoe', 'star': 'star', 'prayer': 'star',
  'dua': 'star', 'paper': 'paper', 'list': 'paper', 'calendar-list': 'paper',
  'forms': 'paper', 'basket': 'basket', 'laundry': 'basket', 'bin-basket': 'basket',
  'coat': 'coat', 'jacket-coat': 'coat', 'coat-hook': 'coat', 'scarf': 'coat',
  'talk': 'talk', 'greet': 'talk', 'ask': 'talk', 'table-talk': 'talk',
  'call': 'talk', 'listen-talk': 'talk', 'say-feeling': 'talk', 'toy': 'toy',
  'ball': 'toy', 'blocks': 'toy', 'puzzle': 'toy', 'dolls': 'toy',
  'cars': 'toy', 'share': 'toy', 'play': 'toy', 'music': 'music',
  'tv': 'music', 'tablet': 'music', 'doctor': 'doctor', 'pill': 'doctor',
  'medicine': 'doctor', 'thermometer': 'doctor', 'plaster': 'doctor', 'bandage': 'doctor',
  'home': 'home', 'door': 'home', 'key': 'home', 'gate': 'home',
  'corner': 'corner', 'calm-corner': 'corner', 'art': 'art', 'draw': 'art', 'brush': 'art',
  'pencil': 'art', 'scissors': 'art', 'walk': 'walk', 'outside-walk': 'walk',
  'bus-stop': 'walk', 'happy': 'face', 'sad': 'face', 'angry': 'face',
  'scared': 'face', 'tired': 'face', 'calm': 'face', 'quiet': 'face',
  'hug': 'face', 'cuddle': 'face', 'family': 'family', 'help': 'family',
  'tidy-together': 'family', 'sock': 'shoe', 'socks': 'shoe', 'trousers': 'shirt',
  'underwear': 'shirt', 'ear': 'ear', 'listen-ear': 'ear', 'eye': 'eye',
  'glasses': 'eye', 'tissue': 'tissue', 'napkin': 'tissue', 'mask': 'tissue',
  'pet': 'pet', 'plant': 'plant', 'shop': 'shop', 'money': 'shop',
  'pay': 'shop', 'ticket': 'shop', 'seat': 'car', 'lights': 'sun',
};

String? pictogram(String icon) => _aliases[icon];

class _PictogramPainter extends CustomPainter {
  _PictogramPainter({
    required this.kind,
    required this.ink,
    required this.accent,
  });

  final String kind;
  final Color ink, accent;

  Paint get _line => Paint()
    ..style = PaintingStyle.stroke
    ..strokeWidth = 2.4
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round
    ..color = ink;

  Paint get _fill => Paint()..color = accent;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width, h = size.height;
    switch (kind) {
      case 'food':
        canvas.drawCircle(Offset(w * .5, h * .5), w * .3, _fill);
        canvas.drawCircle(Offset(w * .5, h * .5), w * .3, _line);
        canvas.drawLine(Offset(w * .5, h * .2), Offset(w * .5, h * .3), _line);
        break;
      case 'plate':
        canvas.drawCircle(Offset(w * .5, h * .52), w * .34, _line);
        canvas.drawCircle(Offset(w * .5, h * .52), w * .18, _fill);
        break;
      case 'spoon':
        canvas.drawOval(
          Rect.fromCenter(center: Offset(w * .5, h * .28), width: w * .26, height: h * .3),
          _fill,
        );
        canvas.drawOval(
          Rect.fromCenter(center: Offset(w * .5, h * .28), width: w * .26, height: h * .3),
          _line,
        );
        canvas.drawLine(Offset(w * .5, h * .44), Offset(w * .5, h * .82), _line);
        break;
      case 'cup':
        final body = Path()
          ..moveTo(w * .3, h * .34)
          ..lineTo(w * .7, h * .34)
          ..lineTo(w * .62, h * .8)
          ..lineTo(w * .38, h * .8)
          ..close();
        canvas.drawPath(body, _fill);
        canvas.drawPath(body, _line);
        canvas.drawLine(Offset(w * .26, h * .34), Offset(w * .74, h * .34), _line);
        break;
      case 'hands':
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(w * .22, h * .44, w * .56, h * .34),
            Radius.circular(w * .14),
          ),
          _line,
        );
        for (var i = 0; i < 3; i++) {
          canvas.drawLine(
            Offset(w * (.32 + i * .18), h * .44),
            Offset(w * (.32 + i * .18), h * .26),
            _line,
          );
        }
        break;
      case 'book':
        final left = Path()
          ..moveTo(w * .5, h * .3)
          ..lineTo(w * .2, h * .24)
          ..lineTo(w * .2, h * .74)
          ..lineTo(w * .5, h * .8);
        final right = Path()
          ..moveTo(w * .5, h * .3)
          ..lineTo(w * .8, h * .24)
          ..lineTo(w * .8, h * .74)
          ..lineTo(w * .5, h * .8);
        canvas.drawPath(left, _fill);
        canvas.drawPath(right, _line);
        canvas.drawPath(left, _line);
        canvas.drawLine(Offset(w * .5, h * .3), Offset(w * .5, h * .8), _line);
        break;
      case 'bag':
        final body = RRect.fromRectAndRadius(
          Rect.fromLTWH(w * .24, h * .36, w * .52, h * .44),
          Radius.circular(w * .1),
        );
        canvas.drawRRect(body, _fill);
        canvas.drawRRect(body, _line);
        canvas.drawArc(
          Rect.fromCircle(center: Offset(w * .5, h * .36), radius: w * .16),
          3.34,
          2.6,
          false,
          _line,
        );
        break;
      case 'sun':
        canvas.drawCircle(Offset(w * .5, h * .5), w * .2, _fill);
        canvas.drawCircle(Offset(w * .5, h * .5), w * .2, _line);
        for (var i = 0; i < 8; i++) {
          final a = i * 3.14159 / 4;
          canvas.drawLine(
            Offset(w * .5 + w * .28 * math.cos(a), h * .5 + w * .28 * math.sin(a)),
            Offset(w * .5 + w * .4 * math.cos(a), h * .5 + w * .4 * math.sin(a)),
            _line,
          );
        }
        break;
      case 'moon':
        final outer = Path()
          ..addOval(Rect.fromCircle(center: Offset(w * .46, h * .5), radius: w * .26));
        final inner = Path()
          ..addOval(Rect.fromCircle(center: Offset(w * .58, h * .42), radius: w * .22));
        canvas.drawPath(Path.combine(PathOperation.difference, outer, inner), _fill);
        break;
      case 'bed':
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(w * .18, h * .48, w * .64, h * .22),
            Radius.circular(w * .06),
          ),
          _fill,
        );
        canvas.drawLine(Offset(w * .18, h * .48), Offset(w * .18, h * .8), _line);
        canvas.drawLine(Offset(w * .82, h * .48), Offset(w * .82, h * .8), _line);
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(w * .24, h * .34, w * .2, h * .14),
            Radius.circular(w * .05),
          ),
          _line,
        );
        canvas.drawLine(Offset(w * .18, h * .48), Offset(w * .82, h * .48), _line);
        break;
      case 'shirt':
        final body = Path()
          ..moveTo(w * .34, h * .26)
          ..lineTo(w * .66, h * .26)
          ..lineTo(w * .78, h * .44)
          ..lineTo(w * .66, h * .52)
          ..lineTo(w * .66, h * .8)
          ..lineTo(w * .34, h * .8)
          ..lineTo(w * .34, h * .52)
          ..lineTo(w * .22, h * .44)
          ..close();
        canvas.drawPath(body, _fill);
        canvas.drawPath(body, _line);
        break;
      case 'teeth':
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(w * .24, h * .3, w * .52, h * .4),
            Radius.circular(w * .1),
          ),
          _line,
        );
        canvas.drawLine(Offset(w * .24, h * .5), Offset(w * .76, h * .5), _line);
        for (var i = 0; i < 3; i++) {
          canvas.drawLine(
            Offset(w * (.34 + i * .16), h * .34),
            Offset(w * (.34 + i * .16), h * .46),
            _line,
          );
        }
        canvas.drawLine(Offset(w * .62, h * .58), Offset(w * .82, h * .82), _line);
        break;
      case 'broom':
        canvas.drawLine(Offset(w * .66, h * .2), Offset(w * .42, h * .58), _line);
        final head = Path()
          ..moveTo(w * .3, h * .58)
          ..lineTo(w * .54, h * .66)
          ..lineTo(w * .44, h * .84)
          ..lineTo(w * .2, h * .76)
          ..close();
        canvas.drawPath(head, _fill);
        canvas.drawPath(head, _line);
        break;
      case 'clock':
        canvas.drawCircle(Offset(w * .5, h * .5), w * .3, _line);
        canvas.drawLine(Offset(w * .5, h * .5), Offset(w * .5, h * .3), _line);
        canvas.drawLine(Offset(w * .5, h * .5), Offset(w * .66, h * .56), _line);
        break;
      case 'car':
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(w * .16, h * .44, w * .68, h * .24),
            Radius.circular(w * .08),
          ),
          _fill,
        );
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(w * .16, h * .44, w * .68, h * .24),
            Radius.circular(w * .08),
          ),
          _line,
        );
        canvas.drawLine(Offset(w * .34, h * .44), Offset(w * .42, h * .3), _line);
        canvas.drawLine(Offset(w * .66, h * .44), Offset(w * .58, h * .3), _line);
        canvas.drawLine(Offset(w * .42, h * .3), Offset(w * .58, h * .3), _line);
        canvas.drawCircle(Offset(w * .32, h * .72), w * .08, _line);
        canvas.drawCircle(Offset(w * .68, h * .72), w * .08, _line);
        break;
      case 'towel':
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(w * .26, h * .26, w * .48, h * .56),
            Radius.circular(w * .06),
          ),
          _fill,
        );
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(w * .26, h * .26, w * .48, h * .56),
            Radius.circular(w * .06),
          ),
          _line,
        );
        canvas.drawLine(Offset(w * .26, h * .46), Offset(w * .74, h * .46), _line);
        break;
      case 'toilet':
        canvas.drawOval(
          Rect.fromLTWH(w * .26, h * .24, w * .48, h * .3),
          _line,
        );
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(w * .3, h * .54, w * .4, h * .26),
            Radius.circular(w * .1),
          ),
          _fill,
        );
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(w * .3, h * .54, w * .4, h * .26),
            Radius.circular(w * .1),
          ),
          _line,
        );
        break;
      case 'shoe':
        final shoe = Path()
          ..moveTo(w * .18, h * .66)
          ..lineTo(w * .46, h * .66)
          ..lineTo(w * .62, h * .5)
          ..lineTo(w * .82, h * .62)
          ..lineTo(w * .82, h * .74)
          ..lineTo(w * .18, h * .74)
          ..close();
        canvas.drawPath(shoe, _fill);
        canvas.drawPath(shoe, _line);
        break;
      case 'star':
        final star = Path();
        for (var i = 0; i < 10; i++) {
          final a = -1.5708 + i * 3.14159 / 5;
          final r = i.isEven ? w * .34 : w * .15;
          final p = Offset(w * .5 + r * math.cos(a), h * .5 + r * math.sin(a));
          i == 0 ? star.moveTo(p.dx, p.dy) : star.lineTo(p.dx, p.dy);
        }
        star.close();
        canvas.drawPath(star, _fill);
        canvas.drawPath(star, _line);
        break;
      case 'paper':
        final sheet = RRect.fromRectAndRadius(
          Rect.fromLTWH(w * .26, h * .2, w * .48, h * .6),
          Radius.circular(w * .05),
        );
        canvas.drawRRect(sheet, _fill);
        canvas.drawRRect(sheet, _line);
        for (var i = 0; i < 3; i++) {
          canvas.drawLine(
            Offset(w * .34, h * (.36 + i * .14)),
            Offset(w * .66, h * (.36 + i * .14)),
            _line,
          );
        }
        break;
      case 'basket':
        final body = Path()
          ..moveTo(w * .24, h * .42)
          ..lineTo(w * .76, h * .42)
          ..lineTo(w * .68, h * .8)
          ..lineTo(w * .32, h * .8)
          ..close();
        canvas.drawPath(body, _fill);
        canvas.drawPath(body, _line);
        canvas.drawArc(
          Rect.fromCircle(center: Offset(w * .5, h * .42), radius: w * .16),
          3.34,
          2.6,
          false,
          _line,
        );
        break;
      case 'coat':
        final coat = Path()
          ..moveTo(w * .5, h * .2)
          ..lineTo(w * .74, h * .34)
          ..lineTo(w * .68, h * .5)
          ..lineTo(w * .68, h * .82)
          ..lineTo(w * .32, h * .82)
          ..lineTo(w * .32, h * .5)
          ..lineTo(w * .26, h * .34)
          ..close();
        canvas.drawPath(coat, _fill);
        canvas.drawPath(coat, _line);
        canvas.drawLine(Offset(w * .5, h * .2), Offset(w * .5, h * .82), _line);
        break;
      case 'talk':
        final one = RRect.fromRectAndRadius(
          Rect.fromLTWH(w * .18, h * .22, w * .44, h * .3),
          Radius.circular(w * .1),
        );
        final two = RRect.fromRectAndRadius(
          Rect.fromLTWH(w * .4, h * .52, w * .44, h * .28),
          Radius.circular(w * .1),
        );
        canvas.drawRRect(one, _fill);
        canvas.drawRRect(one, _line);
        canvas.drawRRect(two, _line);
        break;
      case 'toy':
        canvas.drawCircle(Offset(w * .42, h * .56), w * .24, _fill);
        canvas.drawCircle(Offset(w * .42, h * .56), w * .24, _line);
        canvas.drawRect(
          Rect.fromLTWH(w * .58, h * .5, w * .24, h * .24),
          _line,
        );
        break;
      case 'music':
        canvas.drawOval(
          Rect.fromCenter(center: Offset(w * .36, h * .7), width: w * .26, height: h * .2),
          _fill,
        );
        canvas.drawLine(Offset(w * .48, h * .68), Offset(w * .48, h * .26), _line);
        canvas.drawLine(Offset(w * .48, h * .26), Offset(w * .74, h * .34), _line);
        break;
      case 'doctor':
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(w * .22, h * .26, w * .56, h * .5),
            Radius.circular(w * .08),
          ),
          _line,
        );
        canvas.drawRect(
          Rect.fromCenter(center: Offset(w * .5, h * .51), width: w * .1, height: h * .3),
          _fill,
        );
        canvas.drawRect(
          Rect.fromCenter(center: Offset(w * .5, h * .51), width: w * .3, height: h * .1),
          _fill,
        );
        break;
      case 'home':
        final roof = Path()
          ..moveTo(w * .2, h * .44)
          ..lineTo(w * .5, h * .2)
          ..lineTo(w * .8, h * .44);
        canvas.drawPath(roof, _line);
        final body = RRect.fromRectAndRadius(
          Rect.fromLTWH(w * .28, h * .44, w * .44, h * .36),
          Radius.circular(w * .05),
        );
        canvas.drawRRect(body, _fill);
        canvas.drawRRect(body, _line);
        break;
      case 'art':
        canvas.drawLine(Offset(w * .3, h * .78), Offset(w * .68, h * .24), _line);
        final tip = Path()
          ..moveTo(w * .26, h * .82)
          ..lineTo(w * .34, h * .68)
          ..lineTo(w * .38, h * .78)
          ..close();
        canvas.drawPath(tip, _fill);
        canvas.drawCircle(Offset(w * .76, h * .7), w * .08, _line);
        break;
      case 'walk':
        for (var i = 0; i < 3; i++) {
          canvas.drawOval(
            Rect.fromCenter(
              center: Offset(w * (.3 + i * .18), h * (.7 - i * .18)),
              width: w * .12,
              height: h * .18,
            ),
            Paint()..color = i == 0 ? accent : ink,
          );
        }
        break;
      case 'face':
        canvas.drawCircle(Offset(w * .5, h * .5), w * .3, _fill);
        canvas.drawCircle(Offset(w * .5, h * .5), w * .3, _line);
        canvas.drawCircle(Offset(w * .4, h * .44), 2.6, Paint()..color = ink);
        canvas.drawCircle(Offset(w * .6, h * .44), 2.6, Paint()..color = ink);
        canvas.drawArc(
          Rect.fromCircle(center: Offset(w * .5, h * .5), radius: w * .16),
          0.5,
          2.1,
          false,
          _line,
        );
        break;
      case 'family':
        canvas.drawCircle(Offset(w * .36, h * .38), w * .12, _fill);
        canvas.drawCircle(Offset(w * .64, h * .42), w * .09, _line);
        canvas.drawLine(Offset(w * .36, h * .52), Offset(w * .36, h * .82), _line);
        canvas.drawLine(Offset(w * .36, h * .6), Offset(w * .58, h * .6), _line);
        canvas.drawLine(Offset(w * .64, h * .52), Offset(w * .64, h * .8), _line);
        break;
      case 'ear':
        final ear = Path()
          ..moveTo(w * .6, h * .26)
          ..quadraticBezierTo(w * .3, h * .3, w * .34, h * .58)
          ..quadraticBezierTo(w * .38, h * .8, w * .56, h * .74);
        canvas.drawPath(ear, _line);
        canvas.drawPath(
          Path()
            ..moveTo(w * .56, h * .38)
            ..quadraticBezierTo(w * .42, h * .44, w * .46, h * .6),
          _line,
        );
        break;
      case 'eye':
        final eye = Path()
          ..moveTo(w * .2, h * .5)
          ..quadraticBezierTo(w * .5, h * .24, w * .8, h * .5)
          ..quadraticBezierTo(w * .5, h * .76, w * .2, h * .5);
        canvas.drawPath(eye, _line);
        canvas.drawCircle(Offset(w * .5, h * .5), w * .1, _fill);
        break;
      case 'tissue':
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(w * .22, h * .5, w * .56, h * .3),
            Radius.circular(w * .06),
          ),
          _fill,
        );
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(w * .22, h * .5, w * .56, h * .3),
            Radius.circular(w * .06),
          ),
          _line,
        );
        canvas.drawLine(Offset(w * .44, h * .5), Offset(w * .52, h * .24), _line);
        break;
      case 'pet':
        canvas.drawCircle(Offset(w * .5, h * .58), w * .2, _fill);
        canvas.drawCircle(Offset(w * .5, h * .58), w * .2, _line);
        canvas.drawCircle(Offset(w * .3, h * .34), w * .07, _line);
        canvas.drawCircle(Offset(w * .7, h * .34), w * .07, _line);
        break;
      case 'plant':
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(w * .34, h * .56, w * .32, h * .26),
            Radius.circular(w * .06),
          ),
          _fill,
        );
        canvas.drawLine(Offset(w * .5, h * .56), Offset(w * .5, h * .24), _line);
        canvas.drawOval(
          Rect.fromLTWH(w * .28, h * .28, w * .18, h * .14),
          _line,
        );
        canvas.drawOval(
          Rect.fromLTWH(w * .54, h * .36, w * .18, h * .14),
          _line,
        );
        break;
      case 'shop':
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(w * .22, h * .4, w * .56, h * .4),
            Radius.circular(w * .06),
          ),
          _fill,
        );
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(w * .22, h * .4, w * .56, h * .4),
            Radius.circular(w * .06),
          ),
          _line,
        );
        canvas.drawArc(
          Rect.fromCircle(center: Offset(w * .5, h * .4), radius: w * .18),
          3.34,
          2.6,
          false,
          _line,
        );
        break;
      case 'corner':
        // A quiet corner: two walls meeting, a cushion on the floor.
        canvas.drawLine(Offset(w * .22, h * .18), Offset(w * .22, h * .82), _line);
        canvas.drawLine(Offset(w * .22, h * .82), Offset(w * .84, h * .82), _line);
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(w * .32, h * .56, w * .34, h * .2),
            Radius.circular(w * .08),
          ),
          _fill,
        );
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(w * .32, h * .56, w * .34, h * .2),
            Radius.circular(w * .08),
          ),
          _line,
        );
        break;
      default:
        canvas.drawCircle(Offset(w * .5, h * .5), w * .3, _line);
    }
  }

  @override
  bool shouldRepaint(_PictogramPainter old) =>
      old.kind != kind || old.ink != ink || old.accent != accent;
}
