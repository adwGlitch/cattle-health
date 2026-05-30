import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import 'glass_card.dart';

class ActivityIndicator extends StatelessWidget {
  final int activity;
  final bool isGrazing;
  final bool isStanding;
  final bool hasLooseEar;
  final bool isSensorOk;

  const ActivityIndicator({
    super.key,
    required this.activity,
    required this.isGrazing,
    required this.isStanding,
    required this.hasLooseEar,
    required this.isSensorOk,
  });

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppTheme.accentPurple.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.directions_walk_rounded,
                  color: AppTheme.accentPurple,
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              Text(
                'Activity & Motion',
                style: Theme.of(context).textTheme.titleLarge,
              ),
            ],
          ),
          const SizedBox(height: 16),
          _buildActivityRow(
            context,
            icon: Icons.gps_fixed_rounded,
            label: 'Sensor Orientation',
            value: isSensorOk ? 'OK' : 'Fallen',
            isActive: isSensorOk,
            color: isSensorOk ? AppTheme.accentGreen : AppTheme.accentRed,
          ),
          const SizedBox(height: 10),
          _buildActivityRow(
            context,
            icon: Icons.grass_rounded,
            label: 'Grazing',
            value: isGrazing ? 'Active' : 'Inactive',
            isActive: isGrazing,
            color: AppTheme.accentGreen,
          ),
          const SizedBox(height: 10),
          _buildActivityRow(
            context,
            icon: Icons.height_rounded,
            label: 'Standing',
            value: isStanding ? 'Yes' : 'No',
            isActive: isStanding,
            color: AppTheme.accentBlue,
          ),
          const SizedBox(height: 10),
          _buildActivityRow(
            context,
            icon: Icons.hearing_rounded,
            label: 'Loose Ear',
            value: hasLooseEar ? 'Detected' : 'Normal',
            isActive: hasLooseEar,
            color: hasLooseEar ? AppTheme.accentOrange : AppTheme.accentGreen,
          ),
        ],
      ),
    );
  }

  Widget _buildActivityRow(
    BuildContext context, {
    required IconData icon,
    required String label,
    required String value,
    required bool isActive,
    required Color color,
  }) {
    return Row(
      children: [
        Icon(icon, color: color, size: 18),
        const SizedBox(width: 10),
        Text(
          label,
          style: Theme.of(context).textTheme.bodyMedium,
        ),
        const Spacer(),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.15),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Text(
            value,
            style: TextStyle(
              color: color,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }
}
