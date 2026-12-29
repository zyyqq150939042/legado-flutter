import 'package:flutter/material.dart';

import '../../../core/constants/reader_constants.dart';
import '../../../data/models/reader_config.dart';
import '../utils/page_splitter.dart';
import 'reader_page_canvas.dart';

/// 覆盖翻页引擎（对标 readerLibrary/CoverFlipView.ets）
class CoverFlipView extends StatefulWidget {
  const CoverFlipView({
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
  State<CoverFlipView> createState() => _CoverFlipViewState();
}

class _CoverFlipViewState extends State<CoverFlipView>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  double _dragOffsetX = 0;
  double _animStart = 0;
  double _animEnd = 0;
  int _pendingDirection = 0; // -1 prev, 1 next, 0 cancel

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: ReaderConstants.flipAnimationDuration,
    )..addListener(() {
        setState(() {
          _dragOffsetX =
              _animStart + (_animEnd - _animStart) * Curves.easeOut.transform(_controller.value);
        });
      });
    _controller.addStatusListener((status) async {
      if (status == AnimationStatus.completed) {
        final dir = _pendingDirection;
        _pendingDirection = 0;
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

  void _animateTo(double target, int direction) {
    _animStart = _dragOffsetX;
    _animEnd = target;
    _pendingDirection = direction;
    _controller.forward(from: 0);
  }

  void _handleTapUp(TapUpDetails details, double width) {
    if (_controller.isAnimating) return;
    final x = details.localPosition.dx;
    if (x < width * 0.3) {
      if (widget.prevPage != null) {
        _dragOffsetX = 1;
        _animateTo(width, -1);
      } else {
        widget.onPrevPage();
      }
    } else if (x > width * 0.7) {
      if (widget.nextPage != null) {
        _dragOffsetX = -1;
        _animateTo(-width, 1);
      } else {
        widget.onNextPage();
      }
    } else {
      widget.onCenterTap();
    }
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        return GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTapUp: (d) => _handleTapUp(d, width),
          onHorizontalDragUpdate: (details) {
            if (_controller.isAnimating) return;
            final nextOffset = _dragOffsetX + details.delta.dx;
            if (nextOffset > 0 && widget.prevPage == null) return;
            if (nextOffset < 0 && widget.nextPage == null) return;
            setState(() => _dragOffsetX = nextOffset.clamp(-width, width));
          },
          onHorizontalDragEnd: (details) {
            if (_controller.isAnimating) return;
            final velocity = details.primaryVelocity ?? 0;
            if (_dragOffsetX < -width * 0.2 || velocity < -400) {
              if (widget.nextPage != null) {
                _animateTo(-width, 1);
                return;
              }
            } else if (_dragOffsetX > width * 0.2 || velocity > 400) {
              if (widget.prevPage != null) {
                _animateTo(width, -1);
                return;
              }
            }
            _animateTo(0, 0);
          },
          child: Stack(
            children: [
              // 底层：下一页（当向左拖动当前页时露出）
              if (widget.nextPage != null)
                ReaderPageCanvas(
                  slice: widget.nextPage,
                  config: widget.config,
                  totalProgress: widget.totalProgress,
                  bookName: widget.bookName,
                ),

              // 中层：当前页（向左拖时平移并带右侧边缘阴影）
              Transform.translate(
                offset: Offset(_dragOffsetX < 0 ? _dragOffsetX : 0, 0),
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    boxShadow: _dragOffsetX < 0
                        ? const [
                            BoxShadow(
                              color: Color(0x38000000),
                              blurRadius: 16,
                              offset: Offset(6, 0),
                            ),
                          ]
                        : null,
                  ),
                  child: ReaderPageCanvas(
                    slice: widget.currentPage,
                    config: widget.config,
                    totalProgress: widget.totalProgress,
                    bookName: widget.bookName,
                  ),
                ),
              ),

              // 顶层：上一页（从左侧滑入覆盖当前页）
              if (widget.prevPage != null && _dragOffsetX > 0)
                Transform.translate(
                  offset: Offset(-width + _dragOffsetX, 0),
                  child: DecoratedBox(
                    decoration: const BoxDecoration(
                      boxShadow: [
                        BoxShadow(
                          color: Color(0x38000000),
                          blurRadius: 16,
                          offset: Offset(6, 0),
                        ),
                      ],
                    ),
                    child: ReaderPageCanvas(
                      slice: widget.prevPage,
                      config: widget.config,
                      totalProgress: widget.totalProgress,
                      bookName: widget.bookName,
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
