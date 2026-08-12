import 'package:flutter/material.dart';

import '../../core/constants/app_colors.dart';

class AttendanceItemCard extends StatelessWidget {
  final String date;
  final String day;
  final String checkIn;
  final String checkOut;
  final String totalHours;
  final String location;
  final bool highlighted;

  const AttendanceItemCard({
    super.key,
    required this.date,
    required this.day,
    required this.checkIn,
    required this.checkOut,
    required this.totalHours,
    required this.location,
    this.highlighted = false,
  });

  @override
  Widget build(BuildContext context) {
    final Color backgroundColor =
        highlighted ? AppColors.primary : AppColors.surface;

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 16,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 62,
            height: 68,
            decoration: BoxDecoration(
              color: highlighted ? Colors.white : AppColors.primary,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  date,
                  style: TextStyle(
                    fontSize: 23,
                    fontWeight: FontWeight.w800,
                    color: highlighted ? AppColors.primary : Colors.white,
                  ),
                ),
                Text(
                  day,
                  style: TextStyle(
                    fontSize: 12,
                    color: highlighted ? AppColors.primary : Colors.white,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _TimeColumn(
                      label: 'Check In',
                      value: checkIn,
                      highlighted: highlighted,
                    ),
                    _TimeColumn(
                      label: 'Check Out',
                      value: checkOut,
                      highlighted: highlighted,
                    ),
                    _TimeColumn(
                      label: 'Total',
                      value: totalHours,
                      highlighted: highlighted,
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Icon(
                      Icons.location_on_rounded,
                      size: 15,
                      color: highlighted ? Colors.white : AppColors.primary,
                    ),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        location,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 11,
                          color: highlighted
                              ? Colors.white.withValues(alpha: 0.85)
                              : AppColors.textSoft,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _TimeColumn extends StatelessWidget {
  final String label;
  final String value;
  final bool highlighted;

  const _TimeColumn({
    required this.label,
    required this.value,
    required this.highlighted,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          value,
          style: TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w800,
            color: highlighted ? Colors.white : AppColors.textDark,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: TextStyle(
            fontSize: 11,
            color: highlighted ? Colors.white70 : AppColors.textSoft,
          ),
        ),
      ],
    );
  }
}