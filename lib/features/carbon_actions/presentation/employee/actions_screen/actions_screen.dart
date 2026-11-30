import 'package:flutter/material.dart';

import 'package:eco_sensing_app/core/theme/app_colors.dart';
import 'package:eco_sensing_app/core/theme/app_decorations.dart';
import 'package:eco_sensing_app/features/gamification/presentation/employee/creature_tab/creature_tab.dart';
import 'widgets/gamification_summary_card.dart';
import 'widgets/task_tab.dart';

/// 索引 1: i減碳。上方為小生物與共同資訊，下方切換「任務｜商店｜小生物」
class IReduceCarbonPage extends StatelessWidget {
  const IReduceCarbonPage({super.key});

  static const _tabs = [
    Tab(icon: Icon(Icons.task_alt_outlined), text: '任務'),
    Tab(icon: Icon(Icons.storefront_outlined), text: '商店'),
    Tab(icon: Icon(Icons.pets_outlined), text: '小生物'),
  ];

  @override
  Widget build(BuildContext context) {
    final topInset = MediaQuery.of(context).padding.top;

    return DefaultTabController(
      length: _tabs.length,
      child: Scaffold(
        backgroundColor: AppColors.neutralWarm,
        body: Column(
          children: [
            // 狀態列底色：讓釘選的 TabBar 捲到頂時不壓到狀態列
            Container(height: topInset, color: AppColors.houseGreen),
            Expanded(
              child: NestedScrollView(
                headerSliverBuilder: (context, _) => [
                  const SliverToBoxAdapter(child: _Header()),
                  SliverPersistentHeader(
                    pinned: true,
                    delegate: _TabBarDelegate(
                      const TabBar(
                        tabs: _tabs,
                        labelColor: AppColors.starbucksGreen,
                        unselectedLabelColor: AppColors.textSecondary,
                        indicatorColor: AppColors.greenAccent,
                        indicatorSize: TabBarIndicatorSize.label,
                      ),
                    ),
                  ),
                ],
                body: const TabBarView(
                  children: [
                    TaskTab(),
                    _ComingSoonTab(icon: '🛍️', label: '商店'),
                    CreatureTab(),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// 綠色標題帶，下方疊上共同資訊卡
class _Header extends StatelessWidget {
  const _Header();

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Container(
          height: 96,
          width: double.infinity,
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
          decoration: AppDecorations.featureBand(),
          child: Text(
            'i減碳',
            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
              color: AppColors.white,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        const Padding(
          padding: EdgeInsets.fromLTRB(16, 64, 16, 8),
          child: GamificationSummaryCard(),
        ),
      ],
    );
  }
}

class _TabBarDelegate extends SliverPersistentHeaderDelegate {
  _TabBarDelegate(this.tabBar);

  final TabBar tabBar;

  @override
  double get minExtent => tabBar.preferredSize.height;

  @override
  double get maxExtent => tabBar.preferredSize.height;

  @override
  Widget build(
    BuildContext context,
    double shrinkOffset,
    bool overlapsContent,
  ) {
    return Material(
      color: AppColors.neutralWarm,
      elevation: overlapsContent || shrinkOffset > 0 ? 1 : 0,
      child: tabBar,
    );
  }

  @override
  bool shouldRebuild(_TabBarDelegate oldDelegate) =>
      tabBar != oldDelegate.tabBar;
}

/// 商店分頁（P4）完成前的佔位
class _ComingSoonTab extends StatelessWidget {
  const _ComingSoonTab({required this.icon, required this.label});

  final String icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(icon, style: const TextStyle(fontSize: 48)),
          const SizedBox(height: 12),
          Text('$label分頁建置中', style: Theme.of(context).textTheme.titleMedium),
        ],
      ),
    );
  }
}
