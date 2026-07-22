import 'package:flutter/material.dart';

import '../../../../core/core.dart';
import '../../../../shared/widgets/app_drawer.dart';

class VideosPage extends StatelessWidget {
  const VideosPage({super.key});

  static const _videos = [
    (title: 'تقرير: أزمة مطار كربلاء وتأخر الأشغال', duration: '03:12'),
    (title: 'حوار خاص حول ملف اللجنة الدستورية السورية', duration: '05:47'),
    (title: 'أبرز محطات القمة الاقتصادية العربية', duration: '08:30'),
  ];

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        body: SafeArea(
          bottom: false,
          child: CustomScrollView(
            physics: const BouncingScrollPhysics(),
            slivers: [
              SliverToBoxAdapter(
                child: _VideoHeader(
                  onMenu: () => AppDrawerScope.open(context),
                ),
              ),
              const SliverToBoxAdapter(child: _LiveVideo()),
              const SliverToBoxAdapter(child: _FeaturedDetails()),
              SliverToBoxAdapter(
                child: Divider(color: Theme.of(context).colorScheme.outlineVariant),
              ),
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(18, 20, 18, 24),
                sliver: SliverList.list(
                  children: [
                    const _SectionTitle(),
                    const SizedBox(height: 22),
                    for (final video in _videos) ...[
                      _VideoListItem(
                        title: video.title,
                        duration: video.duration,
                        color: video.duration == '05:47'
                            ? const Color(0xFF251724)
                            : const Color(0xFF1D2729),
                      ),
                      const SizedBox(height: 28),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _VideoHeader extends StatelessWidget {
  const _VideoHeader({required this.onMenu});

  final VoidCallback onMenu;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 70,
      child: Stack(
        alignment: Alignment.center,
        children: [
          const Text('فيديو', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
          PositionedDirectional(
            start: 20,
            child: _RoundIconButton(
              icon: Icons.menu_rounded,
              onPressed: onMenu,
            ),
          ),
          PositionedDirectional(
            end: 20,
            child: _RoundIconButton(
              icon: Icons.search_rounded,
              iconColor: const Color(0xFF5963BE),
              onPressed: () {},
            ),
          ),
        ],
      ),
    );
  }
}

class _RoundIconButton extends StatelessWidget {
  const _RoundIconButton({required this.icon, required this.onPressed, this.iconColor});

  final IconData icon;
  final VoidCallback onPressed;
  final Color? iconColor;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Material(
      color: colors.surface,
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onPressed,
        child: SizedBox(
          width: 42,
          height: 42,
          child: Icon(icon, color: iconColor ?? colors.onSurface, size: 23),
        ),
      ),
    );
  }
}

class _LiveVideo extends StatelessWidget {
  const _LiveVideo();

  @override
  Widget build(BuildContext context) {
    return AspectRatio(
      aspectRatio: 1.43,
      child: ColoredBox(
        color: const Color(0xFF12110F),
        child: Stack(
          alignment: Alignment.center,
          children: [
            PositionedDirectional(
              top: 18,
              start: 17,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
                decoration: BoxDecoration(color: const Color(0xFFBF1639), borderRadius: BorderRadius.circular(2)),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    CircleAvatar(radius: 3.5, backgroundColor: Colors.white),
                    SizedBox(width: 6),
                    Text('مباشر', style: TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w700)),
                  ],
                ),
              ),
            ),
            Material(
              color: const Color(0xFF3B3A38),
              shape: const CircleBorder(side: BorderSide(color: Color(0xFFA9A9A9))),
              child: InkWell(
                onTap: () {},
                customBorder: const CircleBorder(),
                child: const SizedBox(
                  width: 66,
                  height: 66,
                  child: Icon(Icons.play_arrow_rounded, size: 34, color: Color(0xFF090806)),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FeaturedDetails extends StatelessWidget {
  const _FeaturedDetails();

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 21),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('البث المباشر لجلسة البرلمان الكويتي', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800, height: 1.4)),
          const SizedBox(height: 10),
          Text('12,430 مشاهدة الآن', style: TextStyle(fontSize: 13, color: colors.onSurfaceVariant)),
        ],
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle();

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const Text('فيديوهات أخرى', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
        const SizedBox(width: 14),
        Expanded(child: Divider(color: Theme.of(context).colorScheme.outlineVariant, thickness: 1.5)),
      ],
    );
  }
}

class _VideoListItem extends StatelessWidget {
  const _VideoListItem({required this.title, required this.duration, required this.color});

  final String title;
  final String duration;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () {},
      child: Row(
        children: [
          Container(
            width: 120,
            height: 76,
            decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(7)),
            child: Stack(
              children: [
                PositionedDirectional(
                  end: 5,
                  bottom: 5,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                    decoration: BoxDecoration(color: const Color(0xDD050505), borderRadius: BorderRadius.circular(2)),
                    child: Text(duration, textDirection: TextDirection.ltr, style: const TextStyle(color: Colors.white, fontSize: 10)),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Text(
              title,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, height: 1.45),
            ),
          ),
        ],
      ),
    );
  }
}
