import 'package:flutter/material.dart';

import '../state/demo_state.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';
import 'invite_child_screen.dart';
import 'screen_share_screen.dart';

/// Parent "Home" tab: connected device, screen time, location status,
/// family safety tools and the request-screen-share action.
class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key, required this.onOpenLimits});

  final VoidCallback onOpenLimits;

  void _comingSoon(BuildContext context, String name) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          '$name is planned for a later release. We will always say clearly '
          'what a device can and cannot do.',
        ),
      ),
    );
  }

  void _openShare(BuildContext context) {
    if (demo.shareStatus == ShareStatus.declined ||
        demo.shareStatus == ShareStatus.ended) {
      demo.resetShare();
    }
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => const ScreenShareScreen()),
    );
  }

  List<String> _weekLabels() {
    const names = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    final now = DateTime.now();
    return List.generate(7, (i) {
      if (i == 6) return 'Today';
      final d = now.subtract(Duration(days: 6 - i));
      return names[d.weekday - 1];
    });
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: demo,
      builder: (context, _) {
        final week = demo.weeklyMinutes;
        final average = week.reduce((a, b) => a + b) ~/ week.length;
        final locationStale = demo.locationAgeMin > 30;

        return PageBody(
          children: [
            if (demo.shareStatus == ShareStatus.active)
              LiveShareBanner(
                message: 'Screen sharing is live',
                actionLabel: 'View',
                onAction: () => _openShare(context),
              ),

            // Device card
            AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 48,
                        height: 48,
                        decoration: const BoxDecoration(
                          color: AppColors.tealTint,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.smartphone,
                          color: AppColors.tealDark,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              "${demo.childName}'s phone",
                              style: const TextStyle(
                                fontSize: 17,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            Text(
                              demo.childPaired
                                  ? 'Child device connected'
                                  : 'No device connected',
                              style: const TextStyle(color: AppColors.muted),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  if (demo.childPaired) ...[
                    const SizedBox(height: 12),
                    const Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        StatusPill(
                          text: 'Supervision is active',
                          icon: Icons.verified_user_outlined,
                        ),
                        StatusPill(
                          text: 'Synced 2 min ago',
                          icon: Icons.sync,
                          color: AppColors.blueDark,
                          background: AppColors.blueTint,
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 12),

            // Screen time + location
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(
                    child: _StatCard(
                      label: 'Screen time',
                      value: fmtMinutes(demo.totalUsedMin),
                      caption: 'Today so far',
                      icon: Icons.hourglass_bottom,
                      accent: AppColors.blue,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _StatCard(
                      label: 'Location',
                      value: demo.locationShared
                          ? 'Shared by child'
                          : 'Not shared',
                      caption: demo.locationShared
                          ? (locationStale
                              ? 'Last update ${demo.locationAgeMin} min ago — may be out of date'
                              : 'Updated ${demo.locationAgeMin} min ago')
                          : '${demo.childName} has turned sharing off',
                      icon: Icons.place_outlined,
                      accent: AppColors.tealDark,
                    ),
                  ),
                ],
              ),
            ),

            // Weekly chart
            const SectionLabel('This week'),
            AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Daily average: ${fmtMinutes(average)}',
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 16),
                  _WeeklyChart(minutes: week, labels: _weekLabels()),
                ],
              ),
            ),

            // Tools
            const SectionLabel('Family safety tools'),
            AppCard(
              padding: EdgeInsets.zero,
              child: Column(
                children: [
                  _ToolRow(
                    icon: Icons.timer_outlined,
                    title: 'App time limits',
                    onTap: onOpenLimits,
                  ),
                  const Divider(height: 1, color: AppColors.line),
                  _ToolRow(
                    icon: Icons.bedtime_outlined,
                    title: 'Bedtime schedule',
                    onTap: onOpenLimits,
                  ),
                  const Divider(height: 1, color: AppColors.line),
                  _ToolRow(
                    icon: Icons.shield_outlined,
                    title: 'Website safety',
                    onTap: () => _comingSoon(context, 'Website safety'),
                  ),
                  const Divider(height: 1, color: AppColors.line),
                  _ToolRow(
                    icon: Icons.bar_chart_outlined,
                    title: 'Usage report',
                    onTap: () => _comingSoon(context, 'Usage report'),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Actions
            PrimaryButton(
              icon: Icons.screen_share_outlined,
              label: switch (demo.shareStatus) {
                ShareStatus.active => 'View active session',
                ShareStatus.waiting => 'View pending request',
                _ => 'Request screen share',
              },
              onPressed: () => _openShare(context),
            ),
            const Padding(
              padding: EdgeInsets.only(top: 8, bottom: 12),
              child: Text(
                'Child sees and approves request',
                textAlign: TextAlign.center,
                style: TextStyle(color: AppColors.muted),
              ),
            ),
            SecondaryButton(
              icon: Icons.qr_code_2,
              label: "Invite a child's device",
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => const InviteChildScreen(),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.label,
    required this.value,
    required this.caption,
    required this.icon,
    required this.accent,
  });

  final String label;
  final String value;
  final String caption;
  final IconData icon;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 18, color: accent),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  label.toUpperCase(),
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1,
                    color: AppColors.muted,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            value,
            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 4),
          Text(
            caption,
            style: const TextStyle(
              fontSize: 13,
              color: AppColors.muted,
              height: 1.25,
            ),
          ),
        ],
      ),
    );
  }
}

class _ToolRow extends StatelessWidget {
  const _ToolRow({required this.icon, required this.title, required this.onTap});

  final IconData icon;
  final String title;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      onTap: onTap,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
      leading: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: AppColors.blueTint,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Icon(icon, color: AppColors.blueDark, size: 22),
      ),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
      trailing: const Icon(Icons.chevron_right, color: AppColors.muted),
    );
  }
}

class _WeeklyChart extends StatelessWidget {
  const _WeeklyChart({required this.minutes, required this.labels});

  final List<int> minutes;
  final List<String> labels;

  @override
  Widget build(BuildContext context) {
    final maxValue = minutes.reduce((a, b) => a > b ? a : b);
    final last = minutes.length - 1;

    final summary = [
      for (var i = 0; i < minutes.length; i++)
        '${labels[i]} ${fmtMinutes(minutes[i])}',
    ].join(', ');

    return Semantics(
      label: 'Screen time this week. $summary',
      child: ExcludeSemantics(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            for (var i = 0; i < minutes.length; i++)
              Expanded(
                child: Column(
                  children: [
                    SizedBox(
                      height: 120,
                      child: Align(
                        alignment: Alignment.bottomCenter,
                        child: Container(
                          width: 22,
                          height: 120 * minutes[i] / maxValue,
                          decoration: BoxDecoration(
                            color: i == last
                                ? AppColors.teal
                                : AppColors.blueBar,
                            borderRadius: const BorderRadius.vertical(
                              top: Radius.circular(8),
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      labels[i],
                      style: TextStyle(
                        fontSize: 12,
                        color: AppColors.muted,
                        fontWeight:
                            i == last ? FontWeight.w800 : FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}
