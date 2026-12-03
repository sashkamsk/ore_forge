import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('render RuStore icon, feature graphic and launcher mipmaps', () async {
    await _render(512, 512, 'store/icon_512.png', _icon);
    await _render(1024, 500, 'store/feature_1024x500.png', _feature);

    const mipmaps = {
      'mipmap-mdpi': 48,
      'mipmap-hdpi': 72,
      'mipmap-xhdpi': 96,
      'mipmap-xxhdpi': 144,
      'mipmap-xxxhdpi': 192,
    };
    for (final entry in mipmaps.entries) {
      final size = entry.value;
      await _render(size, size,
          'android/app/src/main/res/${entry.key}/ic_launcher.png', _icon);
    }
  });
}

void _icon(ui.Canvas c, ui.Size size) {
  _background(c, size);
  final s = size.width / 150.0;
  final o = ui.Offset((size.width - 108 * s) / 2, (size.height - 108 * s) / 2);
  _mark(c, o, s);
}

void _feature(ui.Canvas c, ui.Size size) {
  _background(c, size);
  _mark(c, const ui.Offset(70, 90), 3.0);
  _text(c, 'Кузнец и Воин', const ui.Offset(430, 170), 64, ui.FontWeight.w800,
      const ui.Color(0xFFF5EDE4));
  _text(c, 'Добывай. Куй. Побеждай.', const ui.Offset(432, 260), 34,
      ui.FontWeight.w600, const ui.Color(0xFFFFA23E));
  _text(c, 'Офлайн-RPG о ремесле и зональных поединках', const ui.Offset(432, 320),
      24, ui.FontWeight.w400, const ui.Color(0xFFC9BBAE));
}

Future<void> _render(
  int w,
  int h,
  String path,
  void Function(ui.Canvas, ui.Size) paint,
) async {
  final recorder = ui.PictureRecorder();
  final canvas = ui.Canvas(recorder, ui.Rect.fromLTWH(0, 0, w.toDouble(), h.toDouble()));
  paint(canvas, ui.Size(w.toDouble(), h.toDouble()));
  final picture = recorder.endRecording();
  final image = await picture.toImage(w, h);
  final data = await image.toByteData(format: ui.ImageByteFormat.png);
  final file = File(path);
  await file.parent.create(recursive: true);
  await file.writeAsBytes(data!.buffer.asUint8List());
  image.dispose();
  picture.dispose();
}

void _background(ui.Canvas c, ui.Size s) {
  final rect = ui.Rect.fromLTWH(0, 0, s.width, s.height);
  c.drawRect(
    rect,
    ui.Paint()
      ..shader = ui.Gradient.radial(
        ui.Offset(s.width * 0.35, s.height * 0.3),
        s.width * 0.9,
        [const ui.Color(0xFF31281F), const ui.Color(0xFF120E0B)],
      ),
  );
  c.drawRect(
    rect,
    ui.Paint()
      ..shader = ui.Gradient.radial(
        ui.Offset(s.width * 0.7, s.height * 0.75),
        s.width * 0.5,
        [const ui.Color(0x33FF6B35), const ui.Color(0x00FF6B35)],
      ),
  );
}

void _mark(ui.Canvas c, ui.Offset o, double s) {
  ui.Path path(List<double> pts) {
    final p = ui.Path();
    p.moveTo(o.dx + pts[0] * s, o.dy + pts[1] * s);
    for (var i = 2; i < pts.length; i += 2) {
      p.lineTo(o.dx + pts[i] * s, o.dy + pts[i + 1] * s);
    }
    p.close();
    return p;
  }

  c.drawPath(
    path([30, 58, 78, 58, 74, 66, 62, 66, 62, 74, 70, 78, 70, 82, 38, 82, 38, 78, 46, 74, 46, 66, 34, 66]),
    ui.Paint()..color = const ui.Color(0xFFFFA23E),
  );
  c.drawPath(path([78, 58, 88, 54, 88, 60, 78, 62]),
      ui.Paint()..color = const ui.Color(0xFFE07B1F));
  c.drawPath(path([44, 30, 64, 30, 64, 40, 44, 40]),
      ui.Paint()..color = const ui.Color(0xFFF5EDE4));
  c.drawPath(path([52, 40, 56, 40, 56, 54, 52, 54]),
      ui.Paint()..color = const ui.Color(0xFFC8763A));
  c.drawPath(
    path([70, 26, 73, 32, 79, 33, 74, 37, 75, 43, 70, 40, 65, 43, 66, 37, 61, 33, 67, 32]),
    ui.Paint()..color = const ui.Color(0xFFFFC857),
  );
}

void _text(ui.Canvas c, String text, ui.Offset at, double size, ui.FontWeight weight,
    ui.Color color) {
  final builder = ui.ParagraphBuilder(ui.ParagraphStyle(maxLines: 2))
    ..pushStyle(ui.TextStyle(color: color, fontSize: size, fontWeight: weight))
    ..addText(text);
  final paragraph = builder.build()
    ..layout(const ui.ParagraphConstraints(width: 560));
  c.drawParagraph(paragraph, at);
}