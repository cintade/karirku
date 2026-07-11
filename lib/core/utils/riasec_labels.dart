/// Util untuk mengubah kode 1-2 huruf RIASEC/DISC jadi label penuh,
/// dipakai untuk subtitle kartu rekomendasi karir ("Investigative · Conventional").
class RiasecLabels {
  static const Map<String, String> _riasec = {
    'R': 'Realistic',
    'I': 'Investigative',
    'A': 'Artistic',
    'S': 'Social',
    'E': 'Enterprising',
    'C': 'Conventional',
  };

  static const Map<String, String> _disc = {
    'D': 'Dominance',
    'I': 'Influence',
    'S': 'Steadiness',
    'C': 'Compliance',
  };

  /// "IR" -> "Investigative · Realistic"
  static String expandRiasec(String code) {
    final clean = code.replaceAll('/', '').replaceAll('-', '').trim();
    final parts = clean.split('').map((c) => _riasec[c.toUpperCase()] ?? c);
    return parts.join(' · ');
  }

  /// "D/I" atau "DI" -> "Dominance · Influence"
  static String expandDisc(String code) {
    final clean = code.replaceAll('/', '').replaceAll('-', '').trim();
    final parts = clean.split('').map((c) => _disc[c.toUpperCase()] ?? c);
    return parts.join(' · ');
  }
}
