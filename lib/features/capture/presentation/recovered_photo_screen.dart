import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../core/router/routes.dart';
import '../../../core/ui/app_scaffold.dart';
import '../domain/camera.dart';
import 'ocr_screen.dart';

/// `/capture/recovered`: a photo taken while Android had stopped the app (to
/// free memory during the camera) came back at start. This screen hands it to
/// the OCR screen, as if the camera had just returned.
class RecoveredPhotoScreen extends StatefulWidget {
  const RecoveredPhotoScreen({super.key});

  @override
  State<RecoveredPhotoScreen> createState() => _RecoveredPhotoScreenState();
}

class _RecoveredPhotoScreenState extends State<RecoveredPhotoScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _open());
  }

  void _open() {
    if (!mounted) return;
    final router = GoRouter.of(context);
    final kept = context.read<RecoveredPhotos>().take();
    if (kept != null) {
      router.pushReplacement(Routes.captureOcr, extra: CaptureInput.photo(kept));
    } else if (router.canPop()) {
      router.pop(); // already taken: nothing to show
    } else {
      router.go(Routes.galaxy);
    }
  }

  @override
  Widget build(BuildContext context) =>
      const AppScaffold(body: Center(child: CircularProgressIndicator(semanticsLabel: 'Ouverture de la photo')));
}
