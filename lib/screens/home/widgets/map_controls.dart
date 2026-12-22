import 'package:flutter/material.dart';

class MapControls extends StatelessWidget {
  final bool isNight;
  final ValueChanged<bool> onTimeChanged;

  const MapControls({
    super.key,
    required this.isNight,
    required this.onTimeChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          decoration: BoxDecoration(
            color: Theme.of(context).cardColor,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.08),
                blurRadius: 12,
              ),
            ],
          ),
          child: const TextField(
            decoration: InputDecoration(
              hintText: 'Search area, ward or landmark',
              prefixIcon: Icon(Icons.search),
              border: InputBorder.none,
              contentPadding: EdgeInsets.symmetric(vertical: 16),
            ),
          ),
        ),

        const SizedBox(height: 12),

        Container(
          padding: const EdgeInsets.all(5),
          decoration: BoxDecoration(
            color: Theme.of(context).cardColor,
            borderRadius: BorderRadius.circular(14),
          ),
          child: Row(
            children: [
              _timeButton(
                context,
                'Daytime',
                Icons.wb_sunny_outlined,
                false,
              ),
              _timeButton(
                context,
                'Nighttime',
                Icons.nightlight_outlined,
                true,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _timeButton(
    BuildContext context,
    String label,
    IconData icon,
    bool night,
  ) {
    final selected = isNight == night;

    return Expanded(
      child: GestureDetector(
        onTap: () => onTimeChanged(night),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 11),
          decoration: BoxDecoration(
            color: selected
                ? Theme.of(context).colorScheme.primary
                : Colors.transparent,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                size: 18,
                color: selected
                    ? Colors.white
                    : Theme.of(context).colorScheme.onSurface,
              ),
              const SizedBox(width: 6),
              Text(
                label,
                style: TextStyle(
                  color: selected
                      ? Colors.white
                      : Theme.of(context).colorScheme.onSurface,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}