import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';

/// Donut chart widget for sales overview
/// Shows target vs achieved sales with proper styling
class DonutChart extends StatelessWidget {
  final double target;
  final double achieved;
  final String date;

  const DonutChart({
    super.key,
    required this.target,
    required this.achieved,
    required this.date,
  });

  @override
  Widget build(BuildContext context) {
    final pending = target - achieved;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE0E0E0)),
      ),
      child: Column(
        children: [
          // Filter pill
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  border: Border.all(color: const Color(0xFFE0E0E0)),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: const Text(
                  "Today's Sales Report",
                  style: TextStyle(fontSize: 12, color: Color(0xFF3C3C43)),
                ),
              ),
              const Spacer(),
              // Legend
              Row(
                children: [
                  _buildLegendItem('Achievement', const Color(0xFF007C2F)),
                  const SizedBox(width: 16),
                  _buildLegendItem('Target Pending', const Color(0xFFE0E0E0)),
                ],
              ),
            ],
          ),
          const SizedBox(height: 24),
          // Chart
          SizedBox(
            height: 200,
            child: Stack(
              alignment: Alignment.center,
              children: [
                PieChart(
                  PieChartData(
                    sectionsSpace: 0,
                    centerSpaceRadius: 60,
                    startDegreeOffset: -90,
                    sections: [
                      PieChartSectionData(
                        color: const Color(0xFF007C2F),
                        value: achieved,
                        title: '',
                        radius: 28,
                      ),
                      PieChartSectionData(
                        color: const Color(0xFFE0E0E0),
                        value: pending,
                        title: '',
                        radius: 28,
                      ),
                    ],
                  ),
                ),
                // Center content
                Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text(
                      'Target',
                      style: TextStyle(fontSize: 14, color: Color(0xFF9E9E9E)),
                    ),
                    Text(
                      target.toInt().toString().replaceAllMapped(
                        RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
                        (Match m) => '${m[1]},',
                      ),
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF1C1C1E),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          // Bottom stats
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                achieved.toInt().toString().replaceAllMapped(
                  RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
                  (Match m) => '${m[1]},',
                ),
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF007C2F),
                ),
              ),
              Text(
                date,
                style: const TextStyle(fontSize: 12, color: Color(0xFF9E9E9E)),
              ),
              Text(
                pending.toInt().toString().replaceAllMapped(
                  RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
                  (Match m) => '${m[1]},',
                ),
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF9E9E9E),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildLegendItem(String label, Color color) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 6),
        Text(
          label,
          style: const TextStyle(fontSize: 10, color: Color(0xFF9E9E9E)),
        ),
      ],
    );
  }
}
