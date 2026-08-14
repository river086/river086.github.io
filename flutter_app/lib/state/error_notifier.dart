import 'package:flutter_riverpod/flutter_riverpod.dart';

// Surfaces persistence/dispatch failures so they reach the user instead of
// being swallowed -- a top-level listener in app.dart shows these as a
// SnackBar/MaterialBanner, then clears them.
class ErrorNotifier extends Notifier<String?> {
  @override
  String? build() => null;

  void report(String message) => state = message;

  void clear() => state = null;
}

final errorNotifierProvider = NotifierProvider<ErrorNotifier, String?>(ErrorNotifier.new);
