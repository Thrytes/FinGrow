import 'dart:math' as math;
import 'package:flutter/material.dart';


class Fintech3DCard extends StatefulWidget {
  final String bankName;
  final String cardNumber;
  final String cardHolder;
  final String expiry;
  final String? cvv;
  final String cardNetwork;
  final String? cardKind;
  final String? colorHex;
  final bool isMasked;
  final VoidCallback? onCardTap;

  const Fintech3DCard({
    super.key,
    required this.bankName,
    required this.cardNumber,
    required this.cardHolder,
    required this.expiry,
    this.cvv,
    required this.cardNetwork,
    this.cardKind,
    this.colorHex,
    this.isMasked = false,
    this.onCardTap,
  });

  @override
  State<Fintech3DCard> createState() => _Fintech3DCardState();
}

class _Fintech3DCardState extends State<Fintech3DCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _flipController;
  late Animation<double> _flipAnimation;


  double _tiltX = 0.0;
  double _tiltY = 0.0;
  bool _isInteracting = false;
  bool _showCvv = false;

  @override
  void initState() {
    super.initState();
    _flipController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 650),
    );
    _flipAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _flipController,
        curve: Curves.easeInOutCubic,
      ),
    );
  }

  @override
  void dispose() {
    _flipController.dispose();
    super.dispose();
  }

  void _toggleFlip() {
    if (_flipController.isAnimating) return;
    if (_flipController.isCompleted) {
      _flipController.reverse();
    } else {
      _flipController.forward();
    }
  }

  void _onPanUpdate(DragUpdateDetails details, Size size) {
    if (size.width == 0 || size.height == 0) return;
    final localX = details.localPosition.dx.clamp(0.0, size.width);
    final localY = details.localPosition.dy.clamp(0.0, size.height);

    setState(() {
      _isInteracting = true;

      _tiltX = (localX / size.width) * 2 - 1.0;
      _tiltY = (localY / size.height) * 2 - 1.0;
    });
  }

  void _onPanEnd(DragEndDetails details) {
    setState(() {
      _isInteracting = false;
      _tiltX = 0.0;
      _tiltY = 0.0;
    });
  }


  LinearGradient _resolveGradient() {
    final hex = (widget.colorHex ?? '').replaceAll('#', '').toUpperCase();
    switch (hex) {
      case '172B4D':
      case '0F172A':
      case '1E293B':

        return const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF334155), Color(0xFF1E293B), Color(0xFF0A0F1D)],
          stops: [0.0, 0.45, 1.0],
        );
      case '0F766E':
      case '065F46':

        return const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF065F46), Color(0xFF059669), Color(0xFF022C22)],
          stops: [0.0, 0.45, 1.0],
        );
      case '64748B':
      case '475569':

        return const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF64748B), Color(0xFF475569), Color(0xFF1E293B)],
          stops: [0.0, 0.45, 1.0],
        );
      case '6D4AFF':
      case '7C3AED':
      case '6B21A8':

        return const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF6B21A8), Color(0xFF7C3AED), Color(0xFF3B0764)],
          stops: [0.0, 0.45, 1.0],
        );
      case 'BE123C':
      case 'F43F5E':

        return const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFBE123C), Color(0xFFF43F5E), Color(0xFF4C0519)],
          stops: [0.0, 0.45, 1.0],
        );
      case '155EEF':
      case '1D4ED8':
      default:

        return const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF1D4ED8), Color(0xFF2563EB), Color(0xFF0F2452)],
          stops: [0.0, 0.45, 1.0],
        );
    }
  }

  Color _resolveShadowColor() {
    final hex = (widget.colorHex ?? '').replaceAll('#', '').toUpperCase();
    switch (hex) {
      case '172B4D':
      case '0F172A':
        return Colors.black.withValues(alpha: 0.55);
      case '0F766E':
      case '065F46':
        return const Color(0xFF059669).withValues(alpha: 0.35);
      case '6D4AFF':
      case '7C3AED':
        return const Color(0xFF7C3AED).withValues(alpha: 0.35);
      case 'BE123C':
      case 'F43F5E':
        return const Color(0xFFF43F5E).withValues(alpha: 0.35);
      default:
        return const Color(0xFF2563EB).withValues(alpha: 0.35);
    }
  }

  @override
  Widget build(BuildContext context) {
    final gradient = _resolveGradient();
    final shadowColor = _resolveShadowColor();

    return LayoutBuilder(
      builder: (context, constraints) {

        final cardWidth = constraints.maxWidth > 0 ? constraints.maxWidth : 360.0;
        final cardHeight = cardWidth / 1.586;

        return Center(
          child: SizedBox(
            width: cardWidth,
            height: cardHeight,
            child: GestureDetector(
              onTap: () {
                _toggleFlip();
                widget.onCardTap?.call();
              },
              onPanUpdate: (d) => _onPanUpdate(d, Size(cardWidth, cardHeight)),
              onPanEnd: _onPanEnd,
              child: AnimatedBuilder(
                animation: _flipAnimation,
                builder: (context, child) {
                  final flipAngle = _flipAnimation.value * math.pi;
                  final isBack = flipAngle >= (math.pi / 2);


                  final rotX = -_tiltY * 0.20;
                  final rotY = _tiltX * 0.22;


                  final transform = Matrix4.identity()
                    ..setEntry(3, 2, 0.0014)
                    ..rotateX(_isInteracting && !isBack ? rotX : 0.0)
                    ..rotateY(flipAngle + (_isInteracting && !isBack ? rotY : 0.0));

                  return Transform(
                    transform: transform,
                    alignment: Alignment.center,
                    child: Container(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(18),
                        boxShadow: [
                          BoxShadow(
                            color: shadowColor,
                            blurRadius: 28,
                            offset: const Offset(0, 14),
                            spreadRadius: -2,
                          ),
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.40),
                            blurRadius: 10,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(18),
                        child: Stack(
                          children: [

                            Container(
                              decoration: BoxDecoration(
                                gradient: gradient,
                                border: Border.all(
                                  color: Colors.white.withValues(alpha: 0.22),
                                  width: 1.2,
                                ),
                              ),
                            ),


                            Positioned.fill(
                              child: Container(
                                decoration: BoxDecoration(
                                  gradient: RadialGradient(
                                    center: const Alignment(-0.6, -0.6),
                                    radius: 1.1,
                                    colors: [
                                      Colors.white.withValues(alpha: 0.22),
                                      Colors.transparent,
                                    ],
                                  ),
                                ),
                              ),
                            ),


                            if (!isBack)
                              _buildFrontFace()
                            else
                              Transform(
                                transform: Matrix4.identity()..rotateY(math.pi),
                                alignment: Alignment.center,
                                child: _buildBackFace(),
                              ),


                            if (!isBack && _isInteracting)
                              Positioned.fill(
                                child: Container(
                                  decoration: BoxDecoration(
                                    gradient: RadialGradient(
                                      center: Alignment(_tiltX, _tiltY),
                                      radius: 0.9,
                                      colors: [
                                        Colors.white.withValues(alpha: 0.32),
                                        Colors.white.withValues(alpha: 0.08),
                                        Colors.transparent,
                                      ],
                                      stops: const [0.0, 0.35, 0.8],
                                    ),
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
            ),
          ),
        );
      },
    );
  }

  Widget _buildFrontFace() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  widget.bankName.toUpperCase(),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontFamily: 'Newsreader',
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1.6,
                    color: Colors.white,
                    shadows: [
                      Shadow(
                        color: Colors.black54,
                        offset: Offset(0, 1.5),
                        blurRadius: 3,
                      ),
                    ],
                  ),
                ),
              ),
              if (widget.cardKind != null)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.18),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.25),
                      width: 0.8,
                    ),
                  ),
                  child: Text(
                    widget.cardKind!.toUpperCase(),
                    style: const TextStyle(
                      fontFamily: 'Plus Jakarta Sans',
                      fontSize: 9,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 0.8,
                      color: Colors.white,
                    ),
                  ),
                ),
            ],
          ),


          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [

              const _EmvChipWidget(),
              const SizedBox(width: 14),

              const _NfcContactlessIcon(),
            ],
          ),


          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              _formatDisplayCardNumber(widget.cardNumber),
              style: const TextStyle(
                fontFamily: 'Consolas',
                fontSize: 19,
                fontWeight: FontWeight.w700,
                letterSpacing: 2.8,
                color: Colors.white,
                shadows: [
                  Shadow(
                    color: Colors.black87,
                    offset: Offset(0, 2),
                    blurRadius: 4,
                  ),
                ],
              ),
            ),
          ),


          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [

              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'CARDHOLDER',
                      style: TextStyle(
                        fontFamily: 'Plus Jakarta Sans',
                        fontSize: 8,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 1.2,
                        color: Colors.white.withValues(alpha: 0.72),
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      widget.cardHolder.isEmpty
                          ? 'VALUED MEMBER'
                          : widget.cardHolder.toUpperCase(),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontFamily: 'Plus Jakarta Sans',
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 1.2,
                        color: Colors.white,
                        shadows: [
                          Shadow(
                            color: Colors.black54,
                            offset: Offset(0, 1),
                            blurRadius: 2,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),


              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'VALID THRU',
                    style: TextStyle(
                      fontFamily: 'Plus Jakarta Sans',
                      fontSize: 8,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1.0,
                      color: Colors.white.withValues(alpha: 0.72),
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    widget.expiry.isEmpty ? 'MM/YY' : widget.expiry,
                    style: const TextStyle(
                      fontFamily: 'Consolas',
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1.0,
                      color: Colors.white,
                      shadows: [
                        Shadow(
                          color: Colors.black54,
                          offset: Offset(0, 1),
                          blurRadius: 2,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(width: 16),


              _CardNetworkLogo(network: widget.cardNetwork),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildBackFace() {
    final last4 = widget.cardNumber.replaceAll(RegExp(r'\D'), '');
    final sigLast4 = last4.length >= 4 ? last4.substring(last4.length - 4) : '••••';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [

        Padding(
          padding: const EdgeInsets.fromLTRB(18, 12, 18, 6),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              Text(
                widget.bankName.toUpperCase(),
                style: TextStyle(
                  fontFamily: 'Newsreader',
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1.2,
                  color: Colors.white.withValues(alpha: 0.75),
                ),
              ),
            ],
          ),
        ),


        Container(
          height: 38,
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color(0xFF131926), Color(0xFF090C14)],
            ),
            border: Border(
              top: BorderSide(color: Colors.white12, width: 0.8),
              bottom: BorderSide(color: Colors.black87, width: 1.2),
            ),
          ),
        ),


        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [

              Container(
                width: 34,
                height: 26,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(4),
                  gradient: const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      Color(0xFFA78BFA),
                      Color(0xFF38BDF8),
                      Color(0xFF4ADE80),
                      Color(0xFFF472B6),
                    ],
                  ),
                  boxShadow: const [
                    BoxShadow(
                      color: Colors.black45,
                      blurRadius: 3,
                      offset: Offset(0, 1),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),


              Expanded(
                child: Container(
                  height: 30,
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  decoration: BoxDecoration(
                    color: const Color(0xFFE2E8F0),
                    borderRadius: BorderRadius.circular(4),
                    border: Border.all(color: const Color(0xFFCBD5E1)),
                  ),
                  alignment: Alignment.centerRight,
                  child: Text(
                    sigLast4,
                    style: const TextStyle(
                      fontFamily: 'Consolas',
                      fontSize: 12,
                      fontWeight: FontWeight.w900,
                      fontStyle: FontStyle.italic,
                      letterSpacing: 2.0,
                      color: Color(0xFF0F172A),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),


              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(4),
                  boxShadow: const [
                    BoxShadow(
                      color: Colors.black38,
                      blurRadius: 4,
                      offset: Offset(0, 1),
                    ),
                  ],
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      _showCvv
                          ? (widget.cvv ?? '789')
                          : '•••',
                      style: const TextStyle(
                        fontFamily: 'Consolas',
                        fontSize: 12,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 1.5,
                        color: Color(0xFF0F172A),
                      ),
                    ),
                    const SizedBox(width: 4),
                    GestureDetector(
                      onTap: () {
                        setState(() {
                          _showCvv = !_showCvv;
                        });
                      },
                      child: Icon(
                        _showCvv
                            ? Icons.visibility_off_rounded
                            : Icons.visibility_rounded,
                        size: 14,
                        color: const Color(0xFF64748B),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),


        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 18),
          child: Text(
            'This card is property of the issuing institution. Authorized signature required. If found, please return to any branch or call customer care.',
            style: TextStyle(
              fontFamily: 'Plus Jakarta Sans',
              fontSize: 7.5,
              height: 1.3,
              color: Colors.white.withValues(alpha: 0.55),
            ),
          ),
        ),
      ],
    );
  }

  String _formatDisplayCardNumber(String raw) {
    if (widget.isMasked) {
      final last4 = widget.cardNumber.replaceAll(RegExp(r'\D'), '');
      final suffix = last4.length >= 4 ? last4.substring(last4.length - 4) : '••••';
      return '••••  ••••  ••••  $suffix';
    }

    final digits = raw.replaceAll(RegExp(r'\D'), '');
    if (digits.isEmpty) {
      return '••••  ••••  ••••  ••••';
    }

    final buffer = StringBuffer();
    for (int i = 0; i < digits.length && i < 16; i++) {
      if (i > 0 && i % 4 == 0) buffer.write('  ');
      buffer.write(digits[i]);
    }

    for (int i = digits.length; i < 16; i++) {
      if (i > 0 && i % 4 == 0) buffer.write('  ');
      buffer.write('•');
    }
    return buffer.toString();
  }
}


class _EmvChipWidget extends StatelessWidget {
  const _EmvChipWidget();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 42,
      height: 32,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(6),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFFF7D768),
            Color(0xFFDFA528),
            Color(0xFFB37A12),
            Color(0xFFFFD978),
          ],
          stops: [0.0, 0.35, 0.65, 1.0],
        ),
        border: Border.all(color: const Color(0xFF996515), width: 1),
        boxShadow: const [
          BoxShadow(
            color: Colors.black45,
            blurRadius: 4,
            offset: Offset(0, 1.5),
          ),
        ],
      ),
      child: CustomPaint(
        painter: _ChipLinesPainter(),
      ),
    );
  }
}

class _ChipLinesPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final darkPaint = Paint()
      ..color = Colors.black.withValues(alpha: 0.45)
      ..strokeWidth = 1.0;
    final lightPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.35)
      ..strokeWidth = 0.8;


    final centerY = size.height / 2;
    canvas.drawLine(Offset(0, centerY), Offset(size.width, centerY), darkPaint);
    canvas.drawLine(Offset(0, centerY + 1), Offset(size.width, centerY + 1), lightPaint);


    final leftX = size.width * 0.36;
    canvas.drawLine(Offset(leftX, 0), Offset(leftX, size.height), darkPaint);
    canvas.drawLine(Offset(leftX + 1, 0), Offset(leftX + 1, size.height), lightPaint);


    final rightX = size.width * 0.64;
    canvas.drawLine(Offset(rightX, 0), Offset(rightX, size.height), darkPaint);
    canvas.drawLine(Offset(rightX + 1, 0), Offset(rightX + 1, size.height), lightPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}


class _NfcContactlessIcon extends StatelessWidget {
  const _NfcContactlessIcon();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 22,
      height: 22,
      child: CustomPaint(
        painter: _NfcPainter(),
      ),
    );
  }
}

class _NfcPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withValues(alpha: 0.90)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.8
      ..strokeCap = StrokeCap.round;

    final rect1 = Rect.fromCircle(center: Offset(size.width * 0.1, size.height * 0.5), radius: 6);
    final rect2 = Rect.fromCircle(center: Offset(size.width * 0.1, size.height * 0.5), radius: 10);
    final rect3 = Rect.fromCircle(center: Offset(size.width * 0.1, size.height * 0.5), radius: 14);

    canvas.drawArc(rect1, -math.pi / 4, math.pi / 2, false, paint);
    canvas.drawArc(rect2, -math.pi / 4, math.pi / 2, false, paint);
    canvas.drawArc(rect3, -math.pi / 4, math.pi / 2, false, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}


class _CardNetworkLogo extends StatelessWidget {
  final String network;

  const _CardNetworkLogo({required this.network});

  @override
  Widget build(BuildContext context) {
    final net = network.toLowerCase().trim();

    if (net.contains('visa')) {
      return const Text(
        'VISA',
        style: TextStyle(
          fontFamily: 'Newsreader',
          fontStyle: FontStyle.italic,
          fontSize: 22,
          fontWeight: FontWeight.w900,
          letterSpacing: 1.5,
          color: Colors.white,
          shadows: [
            Shadow(
              color: Colors.black45,
              offset: Offset(0, 1.5),
              blurRadius: 3,
            ),
          ],
        ),
      );
    }

    if (net.contains('mastercard') || net.contains('master')) {
      return SizedBox(
        width: 36,
        height: 22,
        child: Stack(
          children: [
            Positioned(
              left: 0,
              child: Container(
                width: 22,
                height: 22,
                decoration: const BoxDecoration(
                  color: Color(0xFFEB001B),
                  shape: BoxShape.circle,
                ),
              ),
            ),
            Positioned(
              right: 0,
              child: Container(
                width: 22,
                height: 22,
                decoration: BoxDecoration(
                  color: const Color(0xFFF79E1B).withValues(alpha: 0.95),
                  shape: BoxShape.circle,
                ),
              ),
            ),
          ],
        ),
      );
    }

    if (net.contains('rupay')) {
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text(
            'RuPay',
            style: TextStyle(
              fontFamily: 'Plus Jakarta Sans',
              fontSize: 16,
              fontWeight: FontWeight.w900,
              letterSpacing: 0.4,
              color: Colors.white,
            ),
          ),
          const SizedBox(width: 4),
          Transform(
            transform: Matrix4.skewX(-0.3),
            child: Container(
              width: 5,
              height: 14,
              color: const Color(0xFF00A859),
            ),
          ),
          const SizedBox(width: 2),
          Transform(
            transform: Matrix4.skewX(-0.3),
            child: Container(
              width: 5,
              height: 14,
              color: const Color(0xFFF37023),
            ),
          ),
        ],
      );
    }

    if (net.contains('amex') || net.contains('american')) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
        decoration: BoxDecoration(
          color: const Color(0xFF006FCF),
          borderRadius: BorderRadius.circular(4),
        ),
        child: const Text(
          'AMEX',
          style: TextStyle(
            fontFamily: 'Plus Jakarta Sans',
            fontSize: 11,
            fontWeight: FontWeight.w900,
            letterSpacing: 1.0,
            color: Colors.white,
          ),
        ),
      );
    }

    if (net.contains('discover')) {
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text(
            'DISC',
            style: TextStyle(
              fontFamily: 'Plus Jakarta Sans',
              fontSize: 12,
              fontWeight: FontWeight.w900,
              color: Colors.white,
            ),
          ),
          Container(
            width: 8,
            height: 8,
            decoration: const BoxDecoration(
              color: Color(0xFFFF6000),
              shape: BoxShape.circle,
            ),
          ),
          const Text(
            'VER',
            style: TextStyle(
              fontFamily: 'Plus Jakarta Sans',
              fontSize: 12,
              fontWeight: FontWeight.w900,
              color: Colors.white,
            ),
          ),
        ],
      );
    }


    return Text(
      network.toUpperCase(),
      style: const TextStyle(
        fontFamily: 'Plus Jakarta Sans',
        fontSize: 12,
        fontWeight: FontWeight.w800,
        letterSpacing: 1.1,
        color: Colors.white,
      ),
    );
  }
}
