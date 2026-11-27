import 'package:flutter/material.dart';

import '../core/theme.dart';

/// A scrollable page with a consistent max width and responsive gutters.
class AppPage extends StatelessWidget {
  const AppPage({
    super.key,
    required this.child,
    this.maxWidth = 1080,
    this.padding,
  });

  final Widget child;
  final double maxWidth;
  final EdgeInsets? padding;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final horizontal = constraints.maxWidth >= 1150
            ? 52.0
            : constraints.maxWidth >= 700
            ? 34.0
            : 20.0;

        return SingleChildScrollView(
          padding:
              padding ?? EdgeInsets.fromLTRB(horizontal, 30, horizontal, 36),
          child: Center(
            child: ConstrainedBox(
              constraints: BoxConstraints(maxWidth: maxWidth),
              child: child,
            ),
          ),
        );
      },
    );
  }
}

class GoldRule extends StatelessWidget {
  const GoldRule({super.key, this.width = 34});

  final double width;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: 2,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [AppColors.gold, AppColors.gold.withValues(alpha: 0.2)],
        ),
        borderRadius: BorderRadius.circular(2),
      ),
    );
  }
}

class PageHeader extends StatelessWidget {
  const PageHeader({
    super.key,
    required this.title,
    required this.subtitle,
    this.trailing,
    this.eyebrow,
  });

  final String title;
  final String subtitle;
  final Widget? trailing;
  final String? eyebrow;

  @override
  Widget build(BuildContext context) {
    final desktop = MediaQuery.sizeOf(context).width >= 700;
    final titleStyle = desktop
        ? Theme.of(context).textTheme.headlineLarge!.copyWith(fontSize: 36)
        : Theme.of(context).textTheme.headlineLarge;
    final heading = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const GoldRule(),
        const SizedBox(height: 12),
        if (eyebrow != null) ...[
          SectionLabel(eyebrow!),
          const SizedBox(height: 10),
        ],
        Text(title, style: titleStyle),
        const SizedBox(height: 7),
        Text(
          subtitle,
          style: AppTheme.sans(14.5, color: AppColors.body, height: 1.5),
        ),
      ],
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        if (trailing != null && constraints.maxWidth < 360) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [heading, const SizedBox(height: 12), trailing!],
          );
        }
        return Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Expanded(child: heading),
            if (trailing != null) ...[const SizedBox(width: 18), trailing!],
          ],
        );
      },
    );
  }
}

class SectionLabel extends StatelessWidget {
  const SectionLabel(this.text, {super.key, this.color = AppColors.muted});

  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Text(
      text.toUpperCase(),
      style: AppTheme.sans(
        10.5,
        weight: FontWeight.w700,
        color: color,
        letterSpacing: 1.6,
        height: 1.2,
      ),
    );
  }
}
