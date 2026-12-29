import 'package:flutter/material.dart';

import '../../../core/constants/reader_constants.dart';
import '../../../data/models/reader_config.dart';
import '../utils/page_splitter.dart';
import 'reader_page_canvas.dart';

/// 左右平滑滑动翻页引擎（对标 readerLibrary/SlideFlipView.ets）
class SlideFlipView extends StatefulWidget {
  const SlideFlipView({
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
  State<SlideFlipView> createState() => _SlideFlipViewState();
}

class _SlideFlipViewState extends State<SlideFlipView>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  double _dragOffsetX = 0;
  double _animStart = 0;
  double _animEnd = 0;
  int _pendingDir = 0;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: ReaderConstants.flipAnimationDuration,
    )..addListener(() {
        setState(() {
          _dragOffsetX = _animStart +
              (_animEnd - _animStart) * Curves.easeOutCubic.transform(_controller.value);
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
          setState(() => _dragOffsetX = 0);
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
    _animStart = _dragOffsetX;
    _animEnd = target;
    _pendingDir = dir;
    _controller.forward(from: 0);
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        return GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTapUp: (details) {
            if (_controller.isAnimating) return;
            final x = details.localPosition.dx;
            if (x < width * 0.3) {
              if (widget.prevPage != null) {
                _animateTo(width, -1);
              } else {
                widget.onPrevPage();
              }
            } else if (x > width * 0.7) {
              if (widget.nextPage != null) {
                _animateTo(-width, 1);
              } else {
                widget.onNextPage();
              }
            } else {
              widget.onCenterTap();
            }
          },
          onHorizontalDragUpdate: (details) {
            if (_controller.isAnimating) return;
            final next = _dragOffsetX + details.delta.dx;
            if (next > 0 && widget.prevPage == null) return;
            if (next < 0 && widget.nextPage == null) return;
            setState(() => _dragOffsetX = next.clamp(-width, width));
          },
          onHorizontalDragEnd: (details) {
            if (_controller.isAnimating) return;
            final v = details.primaryVelocity ?? 0;
            if ((_dragOffsetX < -width * 0.2 || v < -400) &&
                widget.nextPage != null) {
              _animateTo(-width, 1);
            } else if ((_dragOffsetX > width * 0.2 || v > 400) &&
                widget.prevPage != null) {
              _animateTo(width, -1);
            } else {
              _animateTo(0, 0);
            }
          },
          child: Stack(
            children: [
              if (widget.prevPage != null)
                Transform.translate(
                  offset: Offset(-width + _dragOffsetX, 0),
                  child: ReaderPageCanvas(
                    slice: widget.prevPage,
                    config: widget.config,
                    totalProgress: widget.totalProgress,
                    bookName: widget.bookName,
                  ),
                ),
              Transform.translate(
                offset: Offset(_dragOffsetX, 0),
                child: ReaderPageCanvas(
                  slice: widget.currentPage,
                  config: widget.config,
                  totalProgress: widget.totalProgress,
                  bookName: widget.bookName,
                ),
              ),
              if (widget.nextPage != null)
                Transform.translate(
                  offset: Offset(width + _dragOffsetX, 0),
                  child: ReaderPageCanvas(
                    slice: widget.nextPage,
                    config: widget.config,
                    totalProgress: widget.totalProgress,
                    bookName: widget.bookName,
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}
