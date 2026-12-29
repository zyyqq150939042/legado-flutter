import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

/// 通用书籍封面组件：支持网络封面缓存与本地/缺省精美排版封面
class BookCoverWidget extends StatelessWidget {
  const BookCoverWidget({
    super.key,
    required this.bookName,
    this.author = '',
    this.coverUrl = '',
    this.width = 66,
    this.height = 90,
    this.borderRadius = 8,
  });

  final String bookName;
  final String author;
  final String coverUrl;
  final double width;
  final double height;
  final double borderRadius;

  static const List<List<Color>> _palettes = [
    [Color(0xFF4F46E5), Color(0xFF818CF8)],
    [Color(0xFFEA580C), Color(0xFFFB923C)],
    [Color(0xFF059669), Color(0xFF34D399)],
    [Color(0xFF0284C7), Color(0xFF38BDF8)],
    [Color(0xFF7C3AED), Color(0xFFA78BFA)],
    [Color(0xFFBE123C), Color(0xFFFB7185)],
  ];

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(borderRadius);
    if (coverUrl.startsWith('http://') || coverUrl.startsWith('https://')) {
      return ClipRRect(
        borderRadius: radius,
        child: CachedNetworkImage(
          imageUrl: coverUrl,
          width: width,
          height: height,
          fit: BoxFit.cover,
          fadeInDuration: const Duration(milliseconds: 120),
          fadeOutDuration: Duration.zero,
          placeholder: (_, __) => _buildFallbackCover(radius),
          errorWidget: (_, __, ___) => _buildFallbackCover(radius),
        ),
      );
    }
    return _buildFallbackCover(radius);
  }

  Widget _buildFallbackCover(BorderRadius radius) {
    final palette = _palettes[bookName.hashCode.abs() % _palettes.length];
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        borderRadius: radius,
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: palette,
        ),
        boxShadow: const [
          BoxShadow(
            color: Color(0x18000000),
            blurRadius: 4,
            offset: Offset(0, 2),
          ),
        ],
      ),
      padding: const EdgeInsets.all(6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            bookName,
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 11.5,
              height: 1.2,
              fontWeight: FontWeight.w700,
            ),
          ),
          if (author.isNotEmpty)
            Text(
              author,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.85),
                fontSize: 9.5,
              ),
            ),
        ],
      ),
    );
  }
}
