import 'package:aether/utils/app_theme_extensions.dart';
import 'package:flutter/material.dart';

class HeaderSection extends StatelessWidget {
  final String userName;

  const HeaderSection({super.key, required this.userName});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                userName.isNotEmpty
                    ? 'Boa noite, $userName.'
                    : 'A jornada te espera.',
                style: context.typography.h1.copyWith(fontSize: 20),
              ),
              const SizedBox(height: 4),
              Text(
                userName.isNotEmpty
                    ? 'O universo está calmo hoje.'
                    : 'Comece sua exploração interna.',
                style: context.typography.body,
              ),
            ],
          ),
        ),
      ],
    );
  }
}
