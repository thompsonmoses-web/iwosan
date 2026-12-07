import 'package:flutter/material.dart';

/// A neutral screen used by the one-tap quick exit. It deliberately does not
/// look like Ìwòsàn, and it clears the previous route from the stack.
class NeutralScreen extends StatelessWidget {
  const NeutralScreen({super.key, this.blank = false});

  /// A plain, content-free screen for people who prefer no weather details.
  final bool blank;

  @override
  Widget build(BuildContext context) {
    if (blank) {
      return const Scaffold(
        backgroundColor: Color(0xFFF4F6F8),
        body: SizedBox.expand(),
      );
    }
    return Scaffold(
      backgroundColor: const Color(0xFFEAF1F7),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(22, 26, 22, 30),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 520),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Row(
                    children: [
                      Icon(
                        Icons.location_on_outlined,
                        size: 16,
                        color: Color(0xFF45637A),
                      ),
                      SizedBox(width: 6),
                      Text(
                        'Lagos, Nigeria',
                        style: TextStyle(
                          color: Color(0xFF45637A),
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 38),
                  const Text(
                    '28°',
                    style: TextStyle(
                      fontSize: 86,
                      height: 1,
                      fontWeight: FontWeight.w300,
                      color: Color(0xFF20394B),
                    ),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'Partly cloudy',
                    style: TextStyle(fontSize: 16, color: Color(0xFF45637A)),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'H: 31°   L: 24°   ·   Feels like 30°',
                    style: TextStyle(fontSize: 12, color: Color(0xFF6B8395)),
                  ),
                  const SizedBox(height: 32),
                  Container(
                    padding: const EdgeInsets.symmetric(vertical: 18),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.72),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: const Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        _Hour(
                          TimeOfDay(hour: 14, minute: 0),
                          '28°',
                          Icons.wb_sunny_outlined,
                        ),
                        _Hour(
                          TimeOfDay(hour: 15, minute: 0),
                          '29°',
                          Icons.wb_sunny_outlined,
                        ),
                        _Hour(
                          TimeOfDay(hour: 16, minute: 0),
                          '28°',
                          Icons.cloud_outlined,
                        ),
                        _Hour(
                          TimeOfDay(hour: 17, minute: 0),
                          '27°',
                          Icons.cloud_outlined,
                        ),
                        _Hour(
                          TimeOfDay(hour: 18, minute: 0),
                          '26°',
                          Icons.nights_stay_outlined,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 28),
                  Container(
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.55),
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: const Row(
                      children: [
                        Icon(Icons.air_rounded, color: Color(0xFF45637A)),
                        SizedBox(width: 14),
                        Text(
                          'Light breeze from the south-west',
                          style: TextStyle(
                            color: Color(0xFF45637A),
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 48),
                  Center(
                    child: TextButton(
                      onPressed: () => Navigator.of(context).pop(),
                      child: const Text(
                        'Open Ìwòsàn',
                        style: TextStyle(color: Color(0xFF7A8E9C)),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Hour extends StatelessWidget {
  const _Hour(this.time, this.temperature, this.icon);

  final TimeOfDay time;
  final String temperature;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final label = '${time.hour.toString().padLeft(2, '0')}:00';
    return Column(
      children: [
        Text(
          label,
          style: const TextStyle(fontSize: 10, color: Color(0xFF6B8395)),
        ),
        const SizedBox(height: 8),
        Icon(icon, size: 18, color: const Color(0xFF45637A)),
        const SizedBox(height: 8),
        Text(
          temperature,
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: Color(0xFF20394B),
          ),
        ),
      ],
    );
  }
}
