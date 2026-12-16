import 'package:flutter/material.dart';

/// Solid studio colors and scenic vacation backdrops available for pas foto output.
enum BackgroundColorOption {
  red(code: 'red', label: 'Merah', hex: '#DB1514', r: 0xDB, g: 0x15, b: 0x14),
  blue(code: 'blue', label: 'Biru', hex: '#0B4EA2', r: 0x0B, g: 0x4E, b: 0xA2),
  white(
    code: 'white',
    label: 'Putih',
    hex: '#FFFFFF',
    r: 0xFF,
    g: 0xFF,
    b: 0xFF,
  ),
  navy(
    code: 'navy',
    label: 'Dongker',
    hex: '#1E2952',
    r: 0x1E,
    g: 0x29,
    b: 0x52,
  ),
  sky(
    code: 'sky',
    label: 'Biru Muda',
    hex: '#5CA9E6',
    r: 0x5C,
    g: 0xA9,
    b: 0xE6,
  ),
  green(
    code: 'green',
    label: 'Hijau',
    hex: '#1B7F5C',
    r: 0x1B,
    g: 0x7F,
    b: 0x5C,
  ),
  yellow(
    code: 'yellow',
    label: 'Kuning',
    hex: '#F4B41A',
    r: 0xF4,
    g: 0xB4,
    b: 0x1A,
  ),
  gray(
    code: 'gray',
    label: 'Abu Studio',
    hex: '#64748B',
    r: 0x64,
    g: 0x74,
    b: 0x8B,
  ),
  beach(
    code: 'beach',
    label: 'Pantai',
    hex: '#38BDF8',
    r: 0x38,
    g: 0xBD,
    b: 0xF8,
    assetPath: 'assets/backgrounds/beach.jpg',
  ),
  ocean(
    code: 'ocean',
    label: 'Lautan',
    hex: '#0284C7',
    r: 0x02,
    g: 0x84,
    b: 0xC7,
    assetPath: 'assets/backgrounds/ocean.jpg',
  ),
  mountain(
    code: 'mountain',
    label: 'Pegunungan',
    hex: '#2E7D6B',
    r: 0x2E,
    g: 0x7D,
    b: 0x6B,
    assetPath: 'assets/backgrounds/mountain.jpg',
  ),
  sunset(
    code: 'sunset',
    label: 'Senja',
    hex: '#EA580C',
    r: 0xEA,
    g: 0x58,
    b: 0x0C,
    assetPath: 'assets/backgrounds/sunset.jpg',
  );

  const BackgroundColorOption({
    required this.code,
    required this.label,
    required this.hex,
    required this.r,
    required this.g,
    required this.b,
    this.assetPath,
  });

  final String code;
  final String label;
  final String hex;
  final int r;
  final int g;
  final int b;
  final String? assetPath;

  bool get isImageBackground => assetPath != null;

  static List<BackgroundColorOption> get solidOptions =>
      values.where((item) => !item.isImageBackground).toList(growable: false);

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
      'Unsupported background code: $code',
    );
  }
}
