import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';
import '../../core/core.dart';

class AppShimmerLoader extends StatelessWidget {
  final int itemCount;
  final double height;
  final double? width;
  final bool isCircular;
  final EdgeInsetsGeometry padding;

  const AppShimmerLoader({
    super.key,
    this.itemCount = 5,
    this.height = 120,
    this.width,
    this.isCircular = false,
    this.padding = const EdgeInsets.symmetric(vertical: AppSpacing.sm),
  });

  @override
  Widget build(BuildContext context) {
    return Shimmer.fromColors(
      baseColor: AppColors.background,
      highlightColor: Colors.grey.shade300,
      child: ListView.separated(
        padding: padding,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: itemCount,
        separatorBuilder: (_, __) => const SizedBox(height: AppSpacing.sm),
        itemBuilder: (context, index) => Container(
          height: height,
          width: width ?? double.infinity,
          decoration: BoxDecoration(
            color: AppColors.background,
            borderRadius: BorderRadius.circular(
              isCircular ? height / 2 : AppSpacing.cardBorderRadius,
            ),
          ),
        ),
      ),
    );
  }
}

class FeedLoadingWidget extends StatelessWidget {
  final int itemCount;

  const FeedLoadingWidget({super.key, this.itemCount = 5});

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      itemCount: itemCount,
      itemBuilder: (context, index) =>
          const AppShimmerLoader(itemCount: 1, height: 200),
    );
  }
}
