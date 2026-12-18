import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';

class ResponsiveLayout extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final double maxWidth;
  final bool scrollable;

  const ResponsiveLayout({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.symmetric(
      horizontal: phoneSideGap,
      vertical: 16,
    ),
    this.maxWidth = 540,
    this.scrollable = true,
  });

  /// The most empty space a page leaves on each side on a phone. Pages may
  /// ask for more, but on a phone screen they get at most this, so content
  /// uses the width instead of leaving wide empty borders.
  static const double phoneSideGap = 16;

  @override
  Widget build(BuildContext context) {
    var resolved = padding.resolve(Directionality.of(context));
    if (MediaQuery.sizeOf(context).width < 600) {
      resolved = resolved.copyWith(
        left: math.min(resolved.left, phoneSideGap),
        right: math.min(resolved.right, phoneSideGap),
      );
    }
    // Keep the last item clear of the phone's gesture bar / home indicator.
    resolved = resolved.copyWith(
      bottom: resolved.bottom + MediaQuery.viewPaddingOf(context).bottom,
    );
    Widget content = Center(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: Padding(padding: resolved, child: child),
      ),
    );

    // A page whose child already scrolls (a SingleChildScrollView or a list)
    // must not be wrapped in a second scroll view: the two fight and the
    // lower part of the page is lost. Give that child the screen's height
    // and let it scroll by itself.
    final childScrolls = child is ScrollView || child is SingleChildScrollView;
    if (childScrolls) {
      return LayoutBuilder(
        builder: (context, constraints) {
          final body = Align(
            alignment: Alignment.topCenter,
            child: ConstrainedBox(
              constraints: BoxConstraints(maxWidth: maxWidth),
              child: Padding(padding: resolved, child: child),
            ),
          );
          if (!constraints.hasBoundedHeight) return body;
          return SizedBox(height: constraints.maxHeight, child: body);
        },
      );
    }

    if (scrollable) {
      return LayoutBuilder(
        builder: (context, constraints) {
          return SingleChildScrollView(
            physics: const ClampingScrollPhysics(),
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: constraints.maxHeight),
              child: _FillHeight(
                viewportHeight: constraints.maxHeight,
                child: content,
              ),
            ),
          );
        },
      );
    }

    return content;
  }
}

/// Like [IntrinsicHeight], so `Spacer`s work in a scrollable page, but a
/// page that holds its own list or grid (which cannot report an intrinsic
/// height) gets exactly the screen height instead of crashing, and the list
/// scrolls inside it.
class _FillHeight extends SingleChildRenderObjectWidget {
  final double viewportHeight;

  const _FillHeight({required this.viewportHeight, required super.child});

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderFillHeight(viewportHeight);

  @override
  void updateRenderObject(
    BuildContext context,
    _RenderFillHeight renderObject,
  ) {
    renderObject.viewportHeight = viewportHeight;
  }
}

class _RenderFillHeight extends RenderProxyBox {
  _RenderFillHeight(this._viewportHeight);

  double _viewportHeight;
  set viewportHeight(double value) {
    if (value == _viewportHeight) return;
    _viewportHeight = value;
    markNeedsLayout();
  }

  /// The content's natural height, or null if it holds a lazy list.
  double? _naturalHeight(double width) {
    final c = child;
    if (c == null) return 0;
    try {
      return c.getMaxIntrinsicHeight(width);
    } on FlutterError {
      return null;
    } on AssertionError {
      return null;
    }
  }

  BoxConstraints _childConstraints(BoxConstraints constraints) {
    final viewport = _viewportHeight.isFinite
        ? _viewportHeight
        : constraints.minHeight;
    final natural = _naturalHeight(constraints.maxWidth);
    final height = natural == null
        ? viewport
        : math.max(natural, constraints.minHeight);
    return constraints.tighten(height: constraints.constrainHeight(height));
  }

  @override
  double computeMinIntrinsicHeight(double width) =>
      _naturalHeight(width) ?? _viewportHeight;

  @override
  double computeMaxIntrinsicHeight(double width) =>
      _naturalHeight(width) ?? _viewportHeight;

  @override
  Size computeDryLayout(BoxConstraints constraints) {
    final c = child;
    if (c == null) return constraints.smallest;
    return c.getDryLayout(_childConstraints(constraints));
  }

  @override
  void performLayout() {
    final c = child;
    if (c == null) {
      size = constraints.smallest;
      return;
    }
    c.layout(_childConstraints(constraints), parentUsesSize: true);
    size = constraints.constrain(c.size);
  }
}
