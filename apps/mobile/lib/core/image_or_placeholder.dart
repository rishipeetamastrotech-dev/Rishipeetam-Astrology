import 'i18n.dart';

import 'package:material_ui/material_ui.dart';

import 'providers.dart';

/// The deity picture, or a plain panel in the identity colour when there is none yet.
class BhairavaPicture extends StatelessWidget {
  const BhairavaPicture(this.b, {super.key, this.fit = BoxFit.cover});

  final Bhairava b;
  final BoxFit fit;

  @override
  Widget build(BuildContext context) => b.hasImage
      ? Semantics(
          label: tr(b.telugu),
          image: true,
          child: Image.asset(b.image, fit: fit, alignment: Alignment.topCenter),
        )
      : Container(
          color: b.colour.withValues(alpha: 0.35),
          alignment: Alignment.center,
          padding: const EdgeInsets.all(12),
          child: Text(tr('చిత్రం ఇంకా లేదు'), textAlign: TextAlign.center),
        );
}
