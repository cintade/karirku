import 'package:flutter/material.dart';

/// Gauge lingkaran persentase, dipakai di layar "Profesi Relevan Kamu"
/// dan "MK Pendukung".
class CircularGauge extends StatelessWidget {
  final double percent; // 0-100
  final Color color;
  final double size;

  const CircularGauge({
    super.key,
    required this.percent,
    this.color = const Color(0xFF6A5AE0),
    this.size = 84,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          SizedBox(
            width: size,
            height: size,
            child: CircularProgressIndicator(
              value: (percent.clamp(0, 100)) / 100,
              strokeWidth: 8,
              backgroundColor: Colors.white24,
              valueColor: AlwaysStoppedAnimation<Color>(color),
            ),
          ),
          Text(
            '${percent.round()}%',
            style: TextStyle(
              fontSize: size * 0.26,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}
