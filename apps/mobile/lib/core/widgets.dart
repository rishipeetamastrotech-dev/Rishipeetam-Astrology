import 'package:material_ui/material_ui.dart';

import '../app/theme.dart';

/// The official wordmark, shown unaltered, with the tagline set under the brand
/// name. It is gold on transparency, so it always sits on a navy panel; only the
/// empty margin of the square is cropped.
class OfficialLogo extends StatelessWidget {
  const OfficialLogo({super.key});

  // Measured on the 500×500 logo file: the brand name spans x 136–471 and ends
  // at y 272. The visible strip is 140 high and starts at y 180.
  static const _nameLeft = 136 / 500;
  static const _nameWidth = 336 / 500;
  static const _taglineTop = (280 - 180) / 500;

  // The emblem ends at x 125 and the name starts at x 136. The name and the
  // tagline move up together, so the two lines as a pair are centred on the
  // emblem.
  static const _split = 131 / 500;
  static const _lift = 14 / 500;

  Widget _strip(_Columns columns) => ClipRect(
    child: Align(
      heightFactor: 0.28,
      child: ClipRect(
        clipper: columns,
        child: Image.asset('assets/logo/rishipeetam.png'),
      ),
    ),
  );

  @override
  Widget build(BuildContext context) => Semantics(
    label: 'Rishipeetam. Ancient wisdom. Modern guidance.',
    image: true,
    excludeSemantics: true,
    child: Container(
      color: Brand.midnightBlue,
      child: LayoutBuilder(
        builder: (context, box) {
          final width = box.maxWidth;
          return Stack(
            children: [
              _strip(const _Columns(0, _split)),
              Transform.translate(
                offset: Offset(0, -width * _lift),
                child: _strip(const _Columns(_split, 1)),
              ),
              Positioned(
                left: width * _nameLeft,
                width: width * _nameWidth,
                top: width * (_taglineTop - _lift),
                // Scaled to the brand name's width, so it never runs past it
                // whatever the screen or font-size setting.
                child: const FittedBox(
                  fit: BoxFit.fitWidth,
                  child: Text(
                    'ANCIENT WISDOM. MODERN GUIDANCE.',
                    maxLines: 1,
                    style: TextStyle(
                      fontFamily: 'Cinzel',
                      color: Brand.gold,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    ),
  );
}

/// Shows only the part of its child between two fractions of its width.
class _Columns extends CustomClipper<Rect> {
  const _Columns(this.from, this.to);

  final double from, to;

  @override
  Rect getClip(Size size) =>
      Rect.fromLTRB(size.width * from, 0, size.width * to, size.height);

  @override
  bool shouldReclip(_Columns old) => old.from != from || old.to != to;
}
