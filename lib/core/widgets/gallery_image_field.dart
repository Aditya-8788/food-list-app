import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

/// Converts between picked photos and the string stored in Firestore.
///
/// Picked photos are saved inside the Firestore document as a data URI, so they
/// must stay well below Firestore's 1 MiB document limit. Older documents hold
/// an http(s) URL instead, which is still supported.
class AppImage {
  AppImage._();

  static String encode(List<int> bytes) =>
      'data:image/jpeg;base64,${base64Encode(bytes)}';

  /// Cheap check that [value] looks displayable, without decoding the photo.
  static bool isSet(String value) {
    final text = value.trim();
    if (text.startsWith('data:image/')) return true;
    final uri = Uri.tryParse(text);
    return uri != null &&
        (uri.scheme == 'http' || uri.scheme == 'https') &&
        uri.host.isNotEmpty;
  }

  /// Image for [value], or null when it is empty or not a usable image.
  static ImageProvider? provider(String value) {
    if (!isSet(value)) return null;
    final text = value.trim();
    if (!text.startsWith('data:')) return NetworkImage(text);

    try {
      return MemoryImage(UriData.parse(text).contentAsBytes());
    } on FormatException {
      return null;
    }
  }
}

/// Photo preview that opens the gallery when tapped.
class GalleryImageField extends StatefulWidget {
  final String value;
  final ValueChanged<String> onChanged;

  /// Spoken description of the photo, e.g. 'hotel photo'.
  final String label;

  /// Longest side, in pixels, the picked photo is shrunk to.
  final double maxDimension;

  /// Photos still larger than this after shrinking are rejected.
  final int maxBytes;

  final ImagePicker? picker;

  const GalleryImageField({
    super.key,
    required this.value,
    required this.onChanged,
    required this.label,
    this.maxDimension = 800,
    this.maxBytes = 600 * 1024,
    this.picker,
  });

  @override
  State<GalleryImageField> createState() => _GalleryImageFieldState();
}

class _GalleryImageFieldState extends State<GalleryImageField> {
  late final ImagePicker _picker = widget.picker ?? ImagePicker();
  late ImageProvider? _image = AppImage.provider(widget.value);
  bool _picking = false;

  @override
  void didUpdateWidget(GalleryImageField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.value != widget.value) {
      _image = AppImage.provider(widget.value);
    }
  }

  Future<void> _pick() async {
    if (_picking) return;
    setState(() => _picking = true);

    try {
      final file = await _picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: widget.maxDimension,
        maxHeight: widget.maxDimension,
        imageQuality: 75,
      );
      if (file == null) return;

      final bytes = await file.readAsBytes();
      if (!mounted) return;

      if (bytes.length > widget.maxBytes) {
        _showMessage('This photo is too large. Please choose a smaller one.');
        return;
      }
      widget.onChanged(AppImage.encode(bytes));
    } catch (_) {
      if (mounted) _showMessage('Could not open the photo. Please try again.');
    } finally {
      if (mounted) setState(() => _picking = false);
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).colorScheme.primary;
    final image = _image;

    return Column(
      children: [
        Semantics(
          button: true,
          label: 'Choose ${widget.label} from gallery',
          child: Material(
            color: primary.withValues(alpha: 0.08),
            borderRadius: BorderRadius.circular(16),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: _pick,
              child: SizedBox(
                height: 170,
                width: double.infinity,
                child: image == null
                    ? _Placeholder(color: primary)
                    : Image(
                        image: image,
                        fit: BoxFit.cover,
                        errorBuilder: (_, _, _) => _Placeholder(color: primary),
                      ),
              ),
            ),
          ),
        ),
        if (widget.value.isNotEmpty)
          Wrap(
            alignment: WrapAlignment.center,
            children: [
              TextButton.icon(
                onPressed: _pick,
                icon: const Icon(Icons.photo_library_outlined),
                label: const Text('Change'),
              ),
              TextButton.icon(
                onPressed: () => widget.onChanged(''),
                icon: const Icon(Icons.delete_outline_rounded),
                label: const Text('Remove'),
              ),
            ],
          ),
        const SizedBox(height: 14),
      ],
    );
  }
}

class _Placeholder extends StatelessWidget {
  final Color color;

  const _Placeholder({required this.color});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(Icons.add_photo_alternate_outlined, color: color, size: 40),
        const SizedBox(height: 8),
        Text(
          'Choose photo from gallery',
          style: TextStyle(color: color, fontWeight: FontWeight.w700),
        ),
      ],
    );
  }
}
