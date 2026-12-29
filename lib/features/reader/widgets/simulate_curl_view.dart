import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../data/models/reader_config.dart';
import '../utils/page_splitter.dart';
import 'reader_page_canvas.dart';

/// 仿真纸质卷页翻页引擎（对标 readerLibrary/SimulateCurlView.ets）
/// 通过 ClipPath + CustomPainter 绘制纸页翻折背面高光与曲面阴影
class SimulateCurlView extends StatefulWidget {
  const SimulateCurlView({
    super.key,
    required this.currentPage,
    required this.prevPage,
    required this.nextPage,
    required this.config,
    required this.totalProgress,
    required this.bookName,
    required this.onNextPage,
    required this.onPrevPage,
    required this.onCenterTap,
  });

  final ReaderPageSlice? currentPage;
  final ReaderPageSlice? prevPage;
  final ReaderPageSlice? nextPage;
  final ReaderConfig config;
  final double totalProgress;
  final String bookName;
  final Future<bool> Function() onNextPage;
  final Future<bool> Function() onPrevPage;
  final VoidCallback onCenterTap;

  @override
  State<SimulateCurlView> createState() => _SimulateCurlViewState();
}

class _SimulateCurlViewState extends State<SimulateCurlView>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  /// progress: 0 表示静止，(0..1] 表示向下一页翻页，[-1..0) 表示向上一页翻页
  double _progress = 0;
  double _animStart = 0;
  double _animEnd = 0;
  double _touchYRatio = 0.65;
  int _pendingDir = 0;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 340),
    )..addListener(() {
        setState(() {
          _progress = _animStart +
              (_animEnd - _animStart) *
                  Curves.easeOutCubic.transform(_controller.value);
        });
      });

    _controller.addStatusListener((status) async {
      if (status == AnimationStatus.completed) {
        final dir = _pendingDir;
        _pendingDir = 0;
        if (dir == 1) {
          await widget.onNextPage();
        } else if (dir == -1) {
          await widget.onPrevPage();
        }
        if (mounted) {
          setState(() => _progress = 0);
        }
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _animateTo(double target, int dir) {
    _animStart = _progress;
    _animEnd = target;
    _pendingDir = dir;
    _controller.forward(from: 0);
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final height = constraints.maxHeight;
        final theme = widget.config.themePreset;

        final turningNext = _progress > 0;
        final turningPrev = _progress < 0;
        final foldFraction = turningNext
            ? _progress.clamp(0.0, 1.0)
            : (turningPrev ? (1.0 + _progress).clamp(0.0, 1.0) : 0.0);

        final topSlice = turningPrev ? widget.prevPage : widget.currentPage;
        final bottomSlice = turningPrev ? widget.currentPage : widget.nextPage;

        return GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTapUp: (details) {
            if (_controller.isAnimating) return;
            _touchYRatio = (details.localPosition.dy / height).clamp(0.2, 0.85);
            final x = details.localPosition.dx;
            if (x < width * 0.3) {
              if (widget.prevPage != null) {
                _progress = -0.02;
                _animateTo(-1.0, -1);
              } else {
                widget.onPrevPage();
              }
            } else if (x > width * 0.7) {
              if (widget.nextPage != null) {
                _progress = 0.02;
                _animateTo(1.0, 1);
              } else {
                widget.onNextPage();
              }
            } else {
              widget.onCenterTap();
            }
          },
          onHorizontalDragStart: (d) {
            if (_controller.isAnimating) return;
            _touchYRatio = (d.localPosition.dy / height).clamp(0.2, 0.85);
          },
          onHorizontalDragUpdate: (d) {
            if (_controller.isAnimating) return;
            _touchYRatio = (d.localPosition.dy / height).clamp(0.2, 0.85);
            final delta = -d.delta.dx / width;
            final next = _progress + delta;
            if (next < 0 && widget.prevPage == null) return;
            if (next > 0 && widget.nextPage == null) return;
            setState(() => _progress = next.clamp(-1.0, 1.0));
          },
          onHorizontalDragEnd: (d) {
            if (_controller.isAnimating) return;
            final vx = d.primaryVelocity ?? 0;
            if ((_progress > 0.22 || vx < -400) && widget.nextPage != null) {
              _animateTo(1.0, 1);
            } else if ((_progress < -0.22 || vx > 400) &&
                widget.prevPage != null) {
              _animateTo(-1.0, -1);
            } else {
              _animateTo(0.0, 0);
            }
          },
          child: Stack(
            children: [
              // 下层露出页
              if (bottomSlice != null)
                ReaderPageCanvas(
                  slice: bottomSlice,
                  config: widget.config,
                  totalProgress: widget.totalProgress,
                  bookName: widget.bookName,
                ),

              // 上层被卷起的页面（使用动态折角裁剪）
              if (topSlice != null)
                ClipPath(
                  clipper: _PageCurlClipper(
                    foldFraction:
                        (turningNext || turningPrev) ? foldFraction : 0.0,
                    touchYRatio: _touchYRatio,
                  ),
                  child: ReaderPageCanvas(
                    slice: topSlice,
                    config: widget.config,
                    totalProgress: widget.totalProgress,
                    bookName: widget.bookName,
                  ),
                ),

              // 仿真纸背卷边与立体光影层
              if (turningNext || turningPrev)
                IgnorePointer(
                  child: CustomPaint(
                    size: Size(width, height),
                    painter: _PageCurlShadowPainter(
                      foldFraction: foldFraction,
                      touchYRatio: _touchYRatio,
                      paperColor: theme.backgroundColor,
                      isNight: theme.isNight,
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}

class _PageCurlClipper extends CustomClipper<Path> {
  const _PageCurlClipper({
    required this.foldFraction,
    required this.touchYRatio,
  });

  final double foldFraction;
  final double touchYRatio;

  @override
  Path getClip(Size size) {
    final path = Path();
    if (foldFraction <= 0.001) {
      path.addRect(Offset.zero & size);
      return path;
    }

    final foldX = size.width * (1.0 - foldFraction);
    final tilt = (touchYRatio - 0.5) * size.width * 0.22 * math.sin(foldFraction * math.pi);
    final topX = (foldX - tilt).clamp(0.0, size.width);
    final bottomX = (foldX + tilt).clamp(0.0, size.width);

    path.moveTo(0, 0);
    path.lineTo(topX, 0);
    path.quadraticBezierTo(
      (foldX + 18 * math.sin(foldFraction * math.pi)).clamp(0.0, size.width),
      size.height * touchYRatio,
      bottomX,
      size.height,
    );
    path.lineTo(0, size.height);
    path.close();
    return path;
  }

  @override
  bool shouldReclip(covariant _PageCurlClipper oldClipper) {
    return oldClipper.foldFraction != foldFraction ||
        oldClipper.touchYRatio != touchYRatio;
  }
}

class _PageCurlShadowPainter extends CustomPainter {
  const _PageCurlShadowPainter({
    required this.foldFraction,
    required this.touchYRatio,
    required this.paperColor,
    required this.isNight,
  });

  final double foldFraction;
  final double touchYRatio;
  final Color paperColor;
  final bool isNight;

  @override
  void paint(Canvas canvas, Size size) {
    if (foldFraction <= 0.005 || foldFraction >= 0.995) return;

    final foldX = size.width * (1.0 - foldFraction);
    final curlWidth = (size.width * 0.14 * math.sin(foldFraction * math.pi))
        .clamp(12.0, 72.0);
    final shadowWidth = curlWidth * 0.65;

    // 1. 投射在下层纸面的右侧阴影
    final dropShadowRect = Rect.fromLTWH(foldX, 0, shadowWidth, size.height);
    final dropPaint = Paint()
      ..shader = LinearGradient(
        colors: [
          Colors.black.withValues(alpha: isNight ? 0.45 : 0.26),
          Colors.transparent,
        ],
      ).createShader(dropShadowRect);
    canvas.drawRect(dropShadowRect, dropPaint);

    // 2. 卷起的纸张背面高光带（模拟纸张厚度与弯曲）
    final backLeft = (foldX - curlWidth).clamp(0.0, size.width);
    final backRect =
        Rect.fromLTWH(backLeft, 0, foldX - backLeft, size.height);
    final backPaperTint = Color.lerp(
      paperColor,
      isNight ? Colors.white : const Color(0xFFD9CDB8),
      0.18,
    )!;

    final backPaint = Paint()
      ..shader = LinearGradient(
        colors: [
          Colors.black.withValues(alpha: 0.14),
          backPaperTint,
          Colors.white.withValues(alpha: isNight ? 0.12 : 0.42),
          Colors.black.withValues(alpha: 0.18),
        ],
        stops: const [0.0, 0.32, 0.72, 1.0],
      ).createShader(backRect);
    canvas.drawRect(backRect, backPaint);
  }

  @override
  bool shouldRepaint(covariant _PageCurlShadowPainter oldDelegate) {
    return oldDelegate.foldFraction != foldFraction ||
        oldDelegate.touchYRatio != touchYRatio ||
        oldDelegate.paperColor != paperColor;
  }
}
