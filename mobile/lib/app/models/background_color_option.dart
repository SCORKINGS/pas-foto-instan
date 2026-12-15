import 'package:flutter/material.dart';

/// Standard background colors available for pas foto output.
enum BackgroundColorOption {
  red(
    code: 'red',
    label: 'Merah',
    hex: '#DB1514',
    r: 0xDB,
    g: 0x15,
    b: 0x14,
  ),
  blue(
    code: 'blue',
    label: 'Biru',
    hex: '#0B4EA2',
    r: 0x0B,
    g: 0x4E,
    b: 0xA2,
  ),
  white(
    code: 'white',
    label: 'Putih',
    hex: '#FFFFFF',
    r: 0xFF,
    g: 0xFF,
    b: 0xFF,
  );

  const BackgroundColorOption({
    required this.code,
    required this.label,
    required this.hex,
    required this.r,
    required this.g,
    required this.b,
  });

  final String code;
  final String label;
  final String hex;
  final int r;
  final int g;
  final int b;

  Color get color => Color.fromARGB(0xFF, r, g, b);

  static BackgroundColorOption fromCode(String code) {
    final normalized = code.trim().toLowerCase();
    for (final option in values) {
      if (option.code == normalized) {
        return option;
      }
    }
    throw ArgumentError.value(
      code,
      'code',
      'Unsupported background color code. Expected: red, blue, white.',
    );
  }
}
