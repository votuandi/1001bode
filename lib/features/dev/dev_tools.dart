import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Whether the developer menu and its screens exist (US-36-AC2): debug
/// builds only. Release and profile builds have neither the menu on Bộ đề
/// nor the `dev/…` routes, so they cannot be reached by address either.
/// Tests override it to check what a release build shows.
final devToolsEnabledProvider = Provider<bool>((ref) => kDebugMode);
