// Ported from curved_labeled_navigation_bar 2.0.6
// (https://github.com/namanh11611/curved_labeled_navigation_bar), the bar
// DEAM-Resto draws, under its license:
//
// Copyright 2022 Nam Anh Nguyen namanh11611@gmail.com
//
// Redistribution and use in source and binary forms, with or without
// modification, are permitted provided that the following conditions are met:
//
// 1. Redistributions of source code must retain the above copyright notice,
// this list of conditions and the following disclaimer.
//
// 2. Redistributions in binary form must reproduce the above copyright notice,
// this list of conditions and the following disclaimer in the documentation
// and/or other materials provided with the distribution.
//
// THIS SOFTWARE IS PROVIDED BY THE COPYRIGHT HOLDERS AND CONTRIBUTORS "AS IS"
// AND ANY EXPRESS OR IMPLIED WARRANTIES, INCLUDING, BUT NOT LIMITED TO, THE
// IMPLIED WARRANTIES OF MERCHANTABILITY AND FITNESS FOR A PARTICULAR PURPOSE
// ARE DISCLAIMED. IN NO EVENT SHALL THE COPYRIGHT HOLDER OR CONTRIBUTORS BE
// LIABLE FOR ANY DIRECT, INDIRECT, INCIDENTAL, SPECIAL, EXEMPLARY, OR
// CONSEQUENTIAL DAMAGES (INCLUDING, BUT NOT LIMITED TO, PROCUREMENT OF
// SUBSTITUTE GOODS OR SERVICES; LOSS OF USE, DATA, OR PROFITS; OR BUSINESS
// INTERRUPTION) HOWEVER CAUSED AND ON ANY THEORY OF LIABILITY, WHETHER IN
// CONTRACT, STRICT LIABILITY, OR TORT (INCLUDING NEGLIGENCE OR OTHERWISE)
// ARISING IN ANY WAY OUT OF THE USE OF THIS SOFTWARE, EVEN IF ADVISED OF THE
// POSSIBILITY OF SUCH DAMAGE.
//
// Changes from the original: it takes DotarBottomBar's items and draws them
// with the design tokens, as DEAM-Resto configured it (65 px tall, the brand
// as bar and circle, a transparent background, 300 ms, other tabs at half
// opacity); it follows a change in the number of tabs, which the original
// read once; and the platform comes from Flutter's `defaultTargetPlatform`
// instead of `universal_io`. The license is also in
// third_party/curved_labeled_navigation_bar/LICENSE.

part of 'dotar_bottom_bar.dart';

/// The notch's width, a fraction of the bar's.
const _notch = 0.2;

/// How far below the bar's top the circle's slot starts, and how far it
/// sinks while it moves between tabs.
const _buttonRise = 105.0;
const _buttonSink = 80.0;

/// How far a tab's icon drops as the circle arrives over it.
const _iconDrop = 40.0;

bool get _isAndroid => defaultTargetPlatform == TargetPlatform.android;
bool get _isIOS => defaultTargetPlatform == TargetPlatform.iOS;

class _CurvedBottomBar extends StatefulWidget {
  const _CurvedBottomBar({
    required this.items,
    required this.currentIndex,
    required this.onTap,
    required this.brand,
  });

  final List<DotarBottomBarItem> items;
  final int currentIndex;
  final ValueChanged<int> onTap;
  final Color brand;

  @override
  State<_CurvedBottomBar> createState() => _CurvedBottomBarState();
}

class _CurvedBottomBarState extends State<_CurvedBottomBar>
    with SingleTickerProviderStateMixin {
  late double _startingPos;
  late int _endingIndex;
  late double _pos;

  /// The tab whose icon the circle shows: the old one until the circle is
  /// closer to the new.
  late int _iconIndex;
  late final AnimationController _controller;
  double _buttonHide = 0;

  int get _length => widget.items.length;

  @override
  void initState() {
    super.initState();
    _iconIndex = widget.currentIndex;
    _pos = widget.currentIndex / _length;
    _startingPos = _pos;
    _endingIndex = widget.currentIndex;
    _controller = AnimationController(vsync: this, value: _pos)
      ..addListener(() {
        setState(() {
          _pos = _controller.value;
          final endingPos = _endingIndex / _length;
          final middle = (endingPos + _startingPos) / 2;
          if ((endingPos - _pos).abs() < (_startingPos - _pos).abs()) {
            _iconIndex = _endingIndex;
          }
          _buttonHide = (1 - ((middle - _pos) / (_startingPos - middle)).abs())
              .abs();
        });
      });
  }

  @override
  void didUpdateWidget(_CurvedBottomBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.items.length != _length) {
      // A tab added or removed moves every position: jump to the selection.
      _controller.stop();
      _pos = widget.currentIndex / _length;
      _startingPos = _pos;
      _endingIndex = widget.currentIndex;
      _iconIndex = widget.currentIndex;
      _controller.value = _pos;
      // At rest the circle is fully risen; the listener just divided 0 by 0.
      _buttonHide = 0;
      return;
    }
    if (oldWidget.currentIndex != widget.currentIndex) {
      _startingPos = _pos;
      _endingIndex = widget.currentIndex;
      _controller.animateTo(
        widget.currentIndex / _length,
        duration: DotarMotion.barSelection,
        curve: DotarMotion.barSelectionCurve,
      );
    }
    if (!_controller.isAnimating) _iconIndex = _endingIndex;
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _tap(int index) {
    if (_controller.isAnimating) return;
    widget.onTap(index);
    setState(() {
      _startingPos = _pos;
      _endingIndex = index;
      _controller.animateTo(
        index / _length,
        duration: DotarMotion.barSelection,
        curve: DotarMotion.barSelectionCurve,
      );
    });
  }

  Color _onBrand(int index) {
    final onBrand = DotarTheme.onBrand(widget.brand);
    return index == widget.currentIndex
        ? onBrand
        : onBrand.withValues(alpha: DotarOpacity.inactive);
  }

  Widget _icon(int index) => Icon(
    widget.items[index].icon,
    color: _onBrand(index),
    size: DotarSizes.barIcon,
  );

  @override
  Widget build(BuildContext context) {
    const height = DotarSizes.curvedBar;
    final textDirection = Directionality.of(context);
    return SizedBox(
      height: height,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final maxWidth = constraints.maxWidth;
          return Align(
            alignment: textDirection == TextDirection.ltr
                ? Alignment.bottomLeft
                : Alignment.bottomRight,
            child: Container(
              color: Colors.transparent,
              width: maxWidth,
              child: ClipRect(
                clipper: _NavClipper(
                  deviceHeight: MediaQuery.sizeOf(context).height,
                ),
                child: Stack(
                  clipBehavior: Clip.none,
                  alignment: Alignment.bottomCenter,
                  children: [
                    Positioned(
                      bottom: height - _buttonRise,
                      left: textDirection == TextDirection.rtl
                          ? null
                          : _pos * maxWidth,
                      right: textDirection == TextDirection.rtl
                          ? _pos * maxWidth
                          : null,
                      width: maxWidth / _length,
                      child: Center(
                        child: Transform.translate(
                          offset: Offset(0, (_buttonHide - 1) * _buttonSink),
                          child: Material(
                            color: widget.brand,
                            type: MaterialType.circle,
                            child: Padding(
                              padding: const EdgeInsets.all(DotarSpacing.lg),
                              child: _icon(_iconIndex),
                            ),
                          ),
                        ),
                      ),
                    ),
                    Positioned(
                      left: 0,
                      right: 0,
                      bottom: 0,
                      child: CustomPaint(
                        painter: _NavPainter(
                          startingLoc: _pos,
                          itemsLength: _length,
                          color: widget.brand,
                          textDirection: textDirection,
                        ),
                        child: const SizedBox(height: height),
                      ),
                    ),
                    Positioned(
                      left: 0,
                      right: 0,
                      bottom: 0,
                      child: SizedBox(
                        height: height,
                        child: Row(
                          children: [
                            for (var i = 0; i < _length; i++)
                              _NavItem(
                                onTap: _tap,
                                position: _pos,
                                length: _length,
                                index: i,
                                label: widget.items[i].label,
                                labelStyle: TextStyle(
                                  fontFamily: DotarFonts.family,
                                  package: DotarFonts.package,
                                  fontSize: DotarTypography.micro,
                                  fontWeight: FontWeight.bold,
                                  letterSpacing: DotarTypography.labelTracking,
                                  color: _onBrand(i),
                                ),
                                selected: i == widget.currentIndex,
                                child: Center(child: _icon(i)),
                              ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  const _NavItem({
    required this.onTap,
    required this.position,
    required this.length,
    required this.index,
    required this.label,
    required this.labelStyle,
    required this.selected,
    required this.child,
  });

  final ValueChanged<int> onTap;
  final double position;
  final int length;
  final int index;
  final String label;
  final TextStyle labelStyle;
  final bool selected;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Semantics(
        button: true,
        selected: selected,
        child: GestureDetector(
          behavior: HitTestBehavior.translucent,
          onTap: () => onTap(index),
          child: Column(
            children: [
              Expanded(flex: 2, child: _buildIcon()),
              Expanded(
                child: Container(
                  alignment: Alignment.center,
                  child: Text(label, style: labelStyle),
                ),
              ),
              SizedBox(height: _isIOS ? 20.0 : 10.0),
            ],
          ),
        ),
      ),
    );
  }

  /// The tab's own icon drops and fades while the circle is over it.
  Widget _buildIcon() {
    final desiredPosition = 1.0 / length * index;
    final difference = (position - desiredPosition).abs();
    final verticalAlignment = 1 - length * difference;
    final opacity = length * difference;
    return Transform.translate(
      offset: Offset(
        0,
        difference < 1.0 / length ? verticalAlignment * _iconDrop : 0,
      ),
      child: Opacity(
        opacity: difference < 1.0 / length * 0.99 ? opacity : 1.0,
        child: child,
      ),
    );
  }
}

/// Clips only the bottom, so the circle can rise above the bar.
class _NavClipper extends CustomClipper<Rect> {
  _NavClipper({required this.deviceHeight});

  final double deviceHeight;

  @override
  Rect getClip(Size size) =>
      Rect.fromLTWH(0, -deviceHeight + size.height, size.width, deviceHeight);

  @override
  bool shouldReclip(_NavClipper oldClipper) =>
      oldClipper.deviceHeight != deviceHeight;
}

/// The bar, with the notch under the circle.
class _NavPainter extends CustomPainter {
  _NavPainter({
    required double startingLoc,
    required int itemsLength,
    required this.color,
    required TextDirection textDirection,
  }) {
    final span = 1.0 / itemsLength;
    final l = startingLoc + (span - _notch) / 2;
    loc = textDirection == TextDirection.rtl ? 0.8 - l : l;
    bottom = _isAndroid ? 0.55 : 0.45;
  }

  final Color color;
  late final double loc;
  late final double bottom;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;
    final path = Path()
      ..moveTo(0, 0)
      ..lineTo(size.width * (loc - 0.05), 0)
      ..cubicTo(
        size.width * (loc + _notch * 0.2),
        size.height * 0.05,
        size.width * loc,
        size.height * bottom,
        size.width * (loc + _notch * 0.5),
        size.height * bottom,
      )
      ..cubicTo(
        size.width * (loc + _notch),
        size.height * bottom,
        size.width * (loc + _notch * 0.8),
        size.height * 0.05,
        size.width * (loc + _notch + 0.05),
        0,
      )
      ..lineTo(size.width, 0)
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(_NavPainter oldDelegate) =>
      oldDelegate.loc != loc ||
      oldDelegate.color != color ||
      oldDelegate.bottom != bottom;
}
