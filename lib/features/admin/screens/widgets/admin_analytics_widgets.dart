import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';
import 'package:reviews_app/features/admin/controllers/admin_controller.dart';
import 'package:reviews_app/localization/app_localizations.dart';
import 'package:reviews_app/utils/constants/colors.dart';
import 'package:reviews_app/utils/constants/sizes.dart';
import 'package:reviews_app/utils/helpers/helper_functions.dart';

class AdminAnalyticsSection extends StatelessWidget {
  const AdminAnalyticsSection({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = AdminController.instance;
    final dark = AppHelperFunctions.isDarkMode(context);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSizes.defaultSpace),
      decoration: BoxDecoration(
        color: dark ? AppColors.darkContainer : AppColors.lightContainer,
        borderRadius: BorderRadius.circular(AppSizes.borderRadiusLg),
        border: Border.all(color: Colors.grey.withValues(alpha: 0.1)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                // 'Platform Statistics',
                txt.platformStatistics,
                style: Theme.of(
                  context,
                ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
              ),
              const Icon(
                Iconsax.chart_21,
                color: AppColors.primaryColor,
                size: 20,
              ),
            ],
          ),
          const SizedBox(height: AppSizes.spaceBtwSections),

          // Compact Horizontal Chart Strip
          SizedBox(
            height: 220,
            child: Obx(
              () => Row(
                children: [
                  // 1. Users Distribution (Donut)
                  Expanded(
                    child: _buildMiniDonutCard(
                      context,
                      // 'Users',
                      txt.users,
                      [
                        PieChartSectionData(
                          value: controller.authenticatedUsers.value.toDouble(),
                          color: Colors.blue,
                          title: '',
                          radius: 12,
                        ),
                        PieChartSectionData(
                          value: controller.anonymousUsers.value.toDouble(),
                          color: Colors.blue.withValues(alpha: 0.3),
                          title: '',
                          radius: 12,
                        ),
                      ],
                      '${controller.authenticatedUsers.value + controller.anonymousUsers.value}',
                    ),
                  ),
                  const SizedBox(width: AppSizes.sm),
                  // 2. Content Balance (Bar)
                  Expanded(
                    child: _buildMiniBarCard(
                      context,
                      // 'Content',
                      txt.content,
                      controller.totalPlaces.value.toDouble(),
                      controller.totalPosts.value.toDouble(),
                      Colors.purple,
                    ),
                  ),
                  const SizedBox(width: AppSizes.sm),
                  // 3. Reports Status (Bar)
                  Expanded(
                    child: _buildMiniBarCard(
                      context,
                      // 'Reports',
                      txt.reports,
                      controller.pendingReports.value.toDouble(),
                      controller.resolvedReports.value.toDouble(),
                      Colors.orange,
                      label1: txt.chartPnd,
                      label2: txt.chartRes,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMiniDonutCard(
    BuildContext context,
    String title,
    List<PieChartSectionData> sections,
    String centerText,
  ) {
    final dark = AppHelperFunctions.isDarkMode(context);
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: dark
            ? Colors.white.withValues(alpha: 0.05)
            : Colors.grey.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Text(
            title,
            style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold),
          ),
          const Spacer(),
          SizedBox(
            height: 80,
            child: Stack(
              alignment: Alignment.center,
              children: [
                PieChart(
                  PieChartData(
                    sections: sections,
                    centerSpaceRadius: 25,
                    sectionsSpace: 2,
                  ),
                ),
                Text(
                  centerText,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
          const Spacer(),
          Directionality(
            textDirection:
                TextDirection.ltr, // Keep aligned with PieChart indices
            child: Wrap(
              alignment: WrapAlignment.center,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 8,
              runSpacing: 4,
              children: [
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _LegendDot(sections[0].color),
                    const SizedBox(width: 4),
                    Text(
                      txt.chartReg,
                      style: const TextStyle(fontSize: 9),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _LegendDot(sections[1].color),
                    const SizedBox(width: 4),
                    Text(
                      txt.chartGst,
                      style: const TextStyle(fontSize: 9),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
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

  Widget _buildMiniBarCard(
    BuildContext context,
    String title,
    double v1,
    double v2,
    Color color, {
    String? label1,
    String? label2,
  }) {
    final dark = AppHelperFunctions.isDarkMode(context);
    final maxV = (v1 > v2 ? v1 : v2);
    final safeMax = maxV == 0 ? 10.0 : maxV * 1.2;

    // Use localized labels if not provided
    final displayLabel1 = label1 ?? txt.chartPlc;
    final displayLabel2 = label2 ?? txt.chartPst;

    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: dark
            ? Colors.white.withValues(alpha: 0.05)
            : Colors.grey.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Text(
            title,
            style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold),
          ),
          const Spacer(),
          SizedBox(
            height: 80,
            child: BarChart(
              BarChartData(
                maxY: safeMax,
                titlesData: const FlTitlesData(show: false),
                gridData: const FlGridData(show: false),
                borderData: FlBorderData(show: false),
                barGroups: [
                  BarChartGroupData(
                    x: 0,
                    barRods: [
                      BarChartRodData(
                        toY: v1,
                        color: color,
                        width: 12,
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ],
                  ),
                  BarChartGroupData(
                    x: 1,
                    barRods: [
                      BarChartRodData(
                        toY: v2,
                        color: color.withValues(alpha: 0.3),
                        width: 12,
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const Spacer(),
          Directionality(
            textDirection:
                TextDirection.ltr, // Keep aligned with BarChart x-axis
            child: Wrap(
              alignment: WrapAlignment.center,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 8,
              runSpacing: 4,
              children: [
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _LegendDot(color),
                    const SizedBox(width: 4),
                    Text(
                      '$displayLabel1:${v1.toInt()}',
                      style: const TextStyle(fontSize: 9),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _LegendDot(color.withValues(alpha: 0.3)),
                    const SizedBox(width: 4),
                    Text(
                      '$displayLabel2:${v2.toInt()}',
                      style: const TextStyle(fontSize: 9),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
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

class _LegendDot extends StatelessWidget {
  final Color color;
  const _LegendDot(this.color);
  @override
  Widget build(BuildContext context) {
    return Container(
      width: 6,
      height: 6,
      decoration: BoxDecoration(color: color, shape: BoxShape.circle),
    );
  }
}
