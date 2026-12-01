import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:http/http.dart' as http;

import 'features/drills/data/mobilelab_repository.dart';
import 'features/drills/presentation/app.dart';
import 'features/drills/presentation/drill_store.dart';

void main() {
  const configured = String.fromEnvironment('MOBILELAB_URL');
  final fallback = Platform.isAndroid
      ? 'http://10.0.2.2:4566'
      : 'http://127.0.0.1:4566';
  runApp(
    EnsayoSeguroApp(
      store: DrillStore(
        MobileLabDrillRepository(
          baseUrl: configured.isEmpty ? fallback : configured,
          client: http.Client(),
        ),
      ),
    ),
  );
}
