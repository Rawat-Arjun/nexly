import 'package:flutter/material.dart';

class HomeHeader extends StatelessWidget {
  const HomeHeader({super.key});

  @override
  Widget build(BuildContext context) {
    final primaryColor = Theme.of(context).colorScheme.primary;

    return Row(
      children: [
        Container(
          width: 42,
          height: 42,
          decoration: BoxDecoration(
            color: primaryColor,
            borderRadius: BorderRadius.circular(14),
          ),
          child: const Icon(
            Icons.health_and_safety_rounded,
            color: Colors.white,
            size: 25,
          ),
        ),
        const SizedBox(width: 10),
        const Text(
          'MeriBaari',
          style: TextStyle(
            color: Color(0xFF183B35),
            fontSize: 19,
            fontWeight: FontWeight.w800,
            letterSpacing: -0.5,
          ),
        ),
        const Spacer(),
        const Icon(
          Icons.location_on_outlined,
          color: Color(0xFF147D6E),
          size: 19,
        ),
        const SizedBox(width: 4),
        const Flexible(
          child: Text(
            'Pune, Maharashtra',
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: Color(0xFF4E625E),
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        const SizedBox(width: 10),
        const CircleAvatar(
          radius: 19,
          backgroundColor: Color(0xFFE0EFEB),
          child: Text(
            'AS',
            style: TextStyle(
              color: Color(0xFF126E61),
              fontSize: 12,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
      ],
    );
  }
}
