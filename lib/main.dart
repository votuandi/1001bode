import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'app/app.dart';
import 'app/licenses.dart';

void main() {
  registerBundledLicenses();
  runApp(const ProviderScope(child: BodeApp()));
}
