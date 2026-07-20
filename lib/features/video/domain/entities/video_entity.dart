class VideoEntity {
  final String id;
  final String title;
  final String duration;
  final bool isLive;
  final int? viewsNow;
  final String? views;
  final String thumbnailUrl;

  const VideoEntity({
    required this.id,
    required this.title,
    required this.duration,
    required this.thumbnailUrl,
    this.isLive = false,
    this.viewsNow,
    this.views,
  });
}
