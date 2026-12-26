import 'package:flutter/material.dart';

import '../../../../core/widgets/gallery_image_field.dart';

/// Dish photo from [url] (a picked photo or a web address), with a tinted
/// placeholder while loading, when none is set, or when it fails to load.
class FoodImage extends StatefulWidget {
  final String url;
  final double? width;
  final double? height;
  final double radius;
  final double iconSize;

  const FoodImage({
    super.key,
    required this.url,
    this.width,
    this.height,
    this.radius = 14,
    this.iconSize = 26,
  });

  /// True when [url] looks like a photo that can be shown.
  static bool hasImage(String url) => AppImage.isSet(url);

  @override
  State<FoodImage> createState() => _FoodImageState();
}

class _FoodImageState extends State<FoodImage> {
  // Kept between builds so picked photos are not decoded again every time.
  late ImageProvider? _image = AppImage.provider(widget.url);

  @override
  void didUpdateWidget(FoodImage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.url != widget.url) _image = AppImage.provider(widget.url);
  }

  @override
  Widget build(BuildContext context) {
    final image = _image;
    final placeholder = _Placeholder(
      width: widget.width,
      height: widget.height,
      iconSize: widget.iconSize,
    );

    return ClipRRect(
      borderRadius: BorderRadius.circular(widget.radius),
      child: image == null
          ? placeholder
          : Image(
              image: image,
              width: widget.width,
              height: widget.height,
              fit: BoxFit.cover,
              errorBuilder: (_, _, _) => placeholder,
              loadingBuilder: (context, child, progress) =>
                  progress == null ? child : placeholder,
            ),
    );
  }
}

class _Placeholder extends StatelessWidget {
  final double? width;
  final double? height;
  final double iconSize;

  const _Placeholder({this.width, this.height, required this.iconSize});

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).colorScheme.primary;
    return Container(
      width: width,
      height: height,
      color: primary.withValues(alpha: 0.1),
      alignment: Alignment.center,
      child: Icon(Icons.fastfood_rounded, color: primary, size: iconSize),
    );
  }
}
