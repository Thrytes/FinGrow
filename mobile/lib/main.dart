import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app/app.dart';
import 'core/native/local_notifications.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const ProviderScope(child: FinGrowApp()));
  WidgetsBinding.instance.addPostFrameCallback((_) {
    unawaited(FinGrowLocalNotifications.initialize().catchError((_) {}));
  });
}
