import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';

import '../core/crisis_resources.dart';
import '../core/theme.dart';

class CrisisResourcesList extends StatelessWidget {
  const CrisisResourcesList({
    super.key,
    required this.resources,
    this.compact = false,
  });

  final List<CrisisResource> resources;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        for (final resource in resources) ...[
          CrisisResourceTile(resource: resource, compact: compact),
          if (resource != resources.last) const SizedBox(height: 9),
        ],
      ],
    );
  }
}

class CrisisResourceTile extends StatelessWidget {
  const CrisisResourceTile({
    super.key,
    required this.resource,
    this.compact = false,
  });

  final CrisisResource resource;
  final bool compact;

  Future<void> _call(BuildContext context) async {
    final digits = resource.phone.replaceAll(RegExp(r'[^0-9+]'), '');
    await _open(
      context,
      Uri(scheme: 'tel', path: digits),
      fallbackLabel: resource.phone,
    );
  }

  Future<void> _whatsapp(BuildContext context) async {
    final raw = resource.whatsapp;
    if (raw == null) return;
    final digits = raw.replaceAll(RegExp(r'[^0-9]'), '');
    final normalized = digits.startsWith('0')
        ? '234${digits.substring(1)}'
        : digits;
    await _open(
      context,
      Uri.parse('https://wa.me/$normalized'),
      fallbackLabel: raw,
    );
  }

  Future<void> _open(
    BuildContext context,
    Uri uri, {
    required String fallbackLabel,
  }) async {
    var launched = false;
    try {
      launched = await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (_) {
      launched = false;
    }

    if (!launched && context.mounted) {
      await Clipboard.setData(ClipboardData(text: fallbackLabel));
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Could not open it here. Number copied: $fallbackLabel',
            ),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final accent = resource.isEmergency ? AppColors.danger : AppColors.forest;
    final background = resource.isEmergency
        ? AppColors.dangerSoft
        : AppColors.paper;

    return Container(
      padding: EdgeInsets.all(compact ? 13 : 15),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: resource.isEmergency
              ? AppColors.danger.withValues(alpha: 0.18)
              : AppColors.line,
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: compact ? 36 : 40,
            height: compact ? 36 : 40,
            decoration: BoxDecoration(
              color: accent.withValues(alpha: 0.10),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              resource.isEmergency
                  ? Icons.emergency_outlined
                  : Icons.support_agent_rounded,
              size: compact ? 17 : 19,
              color: accent,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        resource.name,
                        style: AppTheme.sans(
                          compact ? 13.5 : 14.5,
                          weight: FontWeight.w700,
                          color: AppColors.ink,
                        ),
                      ),
                    ),
                    if (resource.hours != null)
                      Text(
                        resource.hours!,
                        style: AppTheme.sans(10.5, color: AppColors.muted),
                      ),
                  ],
                ),
                const SizedBox(height: 3),
                Text(
                  resource.description,
                  style: AppTheme.sans(
                    compact ? 11.5 : 12.3,
                    color: AppColors.body,
                    height: 1.45,
                  ),
                ),
                const SizedBox(height: 8),
                Wrap(
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 4,
                  children: [
                    Text(
                      resource.phone,
                      style: AppTheme.sans(
                        compact ? 13 : 14,
                        weight: FontWeight.w800,
                        color: accent,
                        letterSpacing: 0.2,
                      ),
                    ),
                    if (resource.whatsapp != null)
                      Text(
                        '· WhatsApp ${resource.whatsapp}',
                        style: AppTheme.sans(10.5, color: AppColors.muted),
                      ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: 4),
          Column(
            children: [
              _ActionIcon(
                icon: Icons.call_outlined,
                tooltip: 'Call ${resource.name}',
                color: accent,
                onTap: () => _call(context),
              ),
              if (resource.whatsapp != null)
                _ActionIcon(
                  icon: Icons.chat_bubble_outline_rounded,
                  tooltip: 'WhatsApp ${resource.name}',
                  color: accent,
                  onTap: () => _whatsapp(context),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ActionIcon extends StatelessWidget {
  const _ActionIcon({
    required this.icon,
    required this.tooltip,
    required this.color,
    required this.onTap,
  });

  final IconData icon;
  final String tooltip;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: Material(
        color: color.withValues(alpha: 0.08),
        shape: const CircleBorder(),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: onTap,
          child: SizedBox(
            width: 34,
            height: 34,
            child: Icon(icon, size: 16, color: color),
          ),
        ),
      ),
    );
  }
}
