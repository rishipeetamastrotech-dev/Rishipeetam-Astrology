import '../../core/i18n.dart';

import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';
import '../../core/providers.dart';

/// Ring order is the list order. It does not claim compass directions, and the
/// centre is left without a deity until a tradition is verified.
class MandalaScreen extends ConsumerWidget {
  const MandalaScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final items = ref.watch(ashtaProvider).items;
    return Scaffold(
      appBar: AppBar(title: Text(tr('అష్ట భైరవ మండలం'))),
      body: SafeArea(
        child: InteractiveViewer(
          maxScale: 3,
          child: Center(
            child: LayoutBuilder(
              builder: (context, box) {
                final side = min(box.maxWidth, box.maxHeight);
                final node = side * 0.25;
                final radius = (side - node) / 2 - 4;
                return SizedBox.square(
                  dimension: side,
                  child: Stack(
                    children: [
                      Positioned.fill(
                        child: CustomPaint(painter: _RingPainter(radius)),
                      ),
                      for (var i = 0; i < items.length; i++)
                        Positioned(
                          left: side / 2 - node / 2 + radius * sin(i * pi / 4),
                          top: side / 2 - node / 2 - radius * cos(i * pi / 4),
                          width: node,
                          height: node,
                          child: _Node(items[i]),
                        ),
                    ],
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

class _Node extends StatelessWidget {
  const _Node(this.b);

  final Bhairava b;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    label: tr(b.telugu),
    child: Material(
      color: Brand.deepBlue,
      shape: CircleBorder(side: BorderSide(color: b.colour, width: 3)),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: () => context.push('/bhairava/${b.id}'),
        child: Padding(
          padding: const EdgeInsets.all(8),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              tr(b.telugu).split(' ').first,
              style: const TextStyle(color: Brand.ivory),
            ),
          ),
        ),
      ),
    ),
  );
}

class _RingPainter extends CustomPainter {
  _RingPainter(this.radius);

  final double radius;

  @override
  void paint(Canvas canvas, Size size) {
    final centre = size.center(Offset.zero);
    final line = Paint()
      ..color = Brand.antiqueGold
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    canvas.drawCircle(centre, radius, line);
    canvas.drawCircle(centre, radius * 0.35, line);
    for (var i = 0; i < 8; i++) {
      final a = i * pi / 4;
      final dir = Offset(sin(a), -cos(a));
      canvas.drawLine(
        centre + dir * (radius * 0.35),
        centre + dir * radius,
        line,
      );
    }
  }

  @override
  bool shouldRepaint(_RingPainter old) => old.radius != radius;
}
