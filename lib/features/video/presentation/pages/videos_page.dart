import 'package:flutter/material.dart';

import '../../../../core/core.dart';
import '../../domain/entities/video_entity.dart';

class VideoPage extends StatefulWidget {
  const VideoPage({super.key});

  @override
  State<VideoPage> createState() => _VideoPageState();
}

class _VideoPageState extends State<VideoPage> {
  // Replace with a real bloc/list once the video feature is wired up.
  final VideoEntity _featured = const VideoEntity(
    id: 'live-1',
    title: 'Ø§Ù„Ø¨Ø« Ø§Ù„Ù…Ø¨Ø§Ø´Ø± Ù„Ø¬Ù„Ø³Ø© Ø§Ù„Ø¨Ø±Ù„Ù…Ø§Ù† Ø§Ù„ÙƒÙˆÙŠØªÙŠ',
    duration: '',
    thumbnailUrl: '',
    isLive: true,
    viewsNow: 12430,
  );

  final List<VideoEntity> _others = const [
    VideoEntity(
      id: 'v-1',
      title: 'ØªÙ‚Ø±ÙŠØ±: Ø£Ø²Ù…Ø© Ù…Ø·Ø§Ø± ÙƒØ±Ø¨Ù„Ø§Ø¡ ÙˆØªØ£Ø®Ø± Ø§Ù„Ø£Ø´ØºØ§Ù„',
      duration: '03:12',
      thumbnailUrl: '',
    ),
    VideoEntity(
      id: 'v-2',
      title: 'Ø­ÙˆØ§Ø± Ø®Ø§Øµ Ø­ÙˆÙ„ Ù…Ù„Ù Ø§Ù„Ù„Ø¬Ù†Ø© Ø§Ù„Ø¯Ø³ØªÙˆØ±ÙŠØ© Ø§Ù„Ø³ÙˆØ±ÙŠØ©',
      duration: '05:47',
      thumbnailUrl: '',
    ),
  ];

  void _openVideo(VideoEntity video) {
    // Hook up navigation to your video player page here.
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: AppColors.background,
        body: SafeArea(
          child: Column(
            children: [
              const _TopBar(),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.lg,
                    AppSpacing.sm,
                    AppSpacing.lg,
                    AppSpacing.xl,
                  ),
                  children: [
                    _FeaturedVideo(video: _featured, onTap: () => _openVideo(_featured)),
                    const SizedBox(height: 16),
                    Text(
                      _featured.title,
                      style: TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 18,
                        height: 1.4,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      _featured.viewsNow != null
                          ? '${_formatViews(_featured.viewsNow!)} Ù…Ø´Ø§Ù‡Ø¯Ø© Ø§Ù„Ø¢Ù†'
                          : '',
                      style: const TextStyle(color: AppColors.textHint, fontSize: 13),
                    ),
                    const SizedBox(height: 22),
                    Row(
                      children: [
                        Text(
                          'ÙÙŠØ¯ÙŠÙˆÙ‡Ø§Øª Ø£Ø®Ø±Ù‰',
                          style: TextStyle(
                            color: AppColors.textPrimary,
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(width: 12),
                        const Expanded(child: Divider(color: Color(0xFFE0DCDC))),
                      ],
                    ),
                    const SizedBox(height: 16),
                    ..._others.map(
                      (video) => Padding(
                        padding: const EdgeInsets.only(bottom: 18),
                        child: _VideoListTile(
                          video: video,
                          onTap: () => _openVideo(video),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        bottomNavigationBar: const _BottomNavBar(),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Top bar: search â€” title â€” menu
// ---------------------------------------------------------------------------
class _TopBar extends StatelessWidget {
  const _TopBar();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.lg,
        vertical: AppSpacing.sm,
      ),
      child: Row(
        children: [
          _RoundIconButton(icon: Icons.search, onTap: () {}),
          const Spacer(),
          Text(
            'ÙÙŠØ¯ÙŠÙˆ',
            style: TextStyle(
              color: AppColors.textPrimary,
              fontSize: 20,
              fontWeight: FontWeight.w800,
            ),
          ),
          const Spacer(),
          _RoundIconButton(icon: Icons.menu, onTap: () {}),
        ],
      ),
    );
  }
}

class _RoundIconButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;

  const _RoundIconButton({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surface,
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: SizedBox(
          width: 42,
          height: 42,
          child: Icon(icon, size: 20, color: AppColors.textSecondary),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Featured (live) video card
// ---------------------------------------------------------------------------
class _FeaturedVideo extends StatelessWidget {
  final VideoEntity video;
  final VoidCallback onTap;

  const _FeaturedVideo({required this.video, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AspectRatio(
        aspectRatio: 16 / 10,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(18),
          child: Stack(
            fit: StackFit.expand,
            children: [
              video.thumbnailUrl.isEmpty
                  ? const ColoredBox(color: Color(0xFF17130F))
                  : Image.network(
                      video.thumbnailUrl,
                      fit: BoxFit.cover,
                      errorBuilder: (_, _, _) => const ColoredBox(color: Color(0xFF17130F)),
                    ),
              if (video.isLive)
                Positioned(
                  top: 14,
                  right: 14,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: AppColors.primary,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: const [
                        Text(
                          'Ù…Ø¨Ø§Ø´Ø±',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        SizedBox(width: 6),
                        CircleAvatar(radius: 3, backgroundColor: Colors.white),
                      ],
                    ),
                  ),
                ),
              Center(
                child: Container(
                  width: 56,
                  height: 56,
                  decoration: const BoxDecoration(
                    color: Color(0x66000000),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.play_arrow_rounded, color: Colors.white, size: 32),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Other-videos list tile
// ---------------------------------------------------------------------------
class _VideoListTile extends StatelessWidget {
  final VideoEntity video;
  final VoidCallback onTap;

  const _VideoListTile({required this.video, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Text(
              video.title,
              textAlign: TextAlign.right,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: AppColors.textPrimary,
                fontSize: 14.5,
                height: 1.4,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          const SizedBox(width: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: SizedBox(
              width: 108,
              height: 78,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  video.thumbnailUrl.isEmpty
                      ? const ColoredBox(color: Color(0xFF2A2530))
                      : Image.network(
                          video.thumbnailUrl,
                          fit: BoxFit.cover,
                          errorBuilder: (_, _, _) => const ColoredBox(color: Color(0xFF2A2530)),
                        ),
                  Positioned(
                    left: 6,
                    bottom: 6,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: const Color(0xB3000000),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        video.duration,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 10.5,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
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
}

// ---------------------------------------------------------------------------
// Bottom navigation bar (video tab selected)
// ---------------------------------------------------------------------------
class _BottomNavBar extends StatelessWidget {
  const _BottomNavBar();

  @override
  Widget build(BuildContext context) {
    const items = [
      _NavItem(icon: Icons.home, label: 'Ø§Ù„Ø±Ø¦ÙŠØ³ÙŠØ©'),
      _NavItem(icon: Icons.grid_view_outlined, label: 'Ø§Ù„Ø£Ù‚Ø³Ø§Ù…'),
      _NavItem(icon: Icons.play_circle_outline, label: 'ÙÙŠØ¯ÙŠÙˆ'),
      _NavItem(icon: Icons.bookmark_border, label: 'Ù…Ø­ÙÙˆØ¸Ø§ØªÙŠ'),
      _NavItem(icon: Icons.person_outline, label: 'Ø­Ø³Ø§Ø¨ÙŠ'),
    ];

    return SafeArea(
      top: false,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 8),
        decoration: BoxDecoration(
          color: AppColors.surface,
          boxShadow: AppColors.softShadow,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            for (int i = 0; i < items.length; i++)
              _BottomNavButton(item: items[i], selected: i == 2),
          ],
        ),
      ),
    );
  }
}

class _NavItem {
  final IconData icon;
  final String label;

  const _NavItem({required this.icon, required this.label});
}

class _BottomNavButton extends StatelessWidget {
  final _NavItem item;
  final bool selected;

  const _BottomNavButton({required this.item, required this.selected});

  @override
  Widget build(BuildContext context) {
    final color = selected ? AppColors.primary : AppColors.textHint;
    return InkWell(
      onTap: () {},
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(item.icon, size: 22, color: color),
            const SizedBox(height: 4),
            Text(
              item.label,
              style: TextStyle(
                fontSize: 10.5,
                color: color,
                fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

String _formatViews(int views) {
  final str = views.toString();
  final buffer = StringBuffer();
  for (int i = 0; i < str.length; i++) {
    if (i > 0 && (str.length - i) % 3 == 0) buffer.write(',');
    buffer.write(str[i]);
  }
  return buffer.toString();
}