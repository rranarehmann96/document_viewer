import 'package:flutter/material.dart';

extension ContextColors on BuildContext {
  ColorScheme get cs => Theme.of(this).colorScheme;
}

