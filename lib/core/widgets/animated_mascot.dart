import 'package:flutter/material.dart';
import 'package:flutter/widget_previews.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:umdeutsch/preview_app.dart';

class AnimatedMascot extends StatefulWidget {
  const AnimatedMascot({this.width = 180, this.height = 211, super.key});

  final double width;
  final double height;

  @override
  State<AnimatedMascot> createState() => _AnimatedMascotState();
}

class _AnimatedMascotState extends State<AnimatedMascot>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<Offset> _eyeOffset;
  bool? _animationsDisabled;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 8),
    );
    _eyeOffset = TweenSequence<Offset>([
      TweenSequenceItem(tween: ConstantTween(Offset.zero), weight: 60),
      TweenSequenceItem(
        tween: _glance(Offset.zero, const Offset(2, -1)),
        weight: 5,
      ),
      TweenSequenceItem(tween: ConstantTween(const Offset(2, -1)), weight: 8),
      TweenSequenceItem(
        tween: _glance(const Offset(2, -1), Offset.zero),
        weight: 5,
      ),
      TweenSequenceItem(tween: ConstantTween(Offset.zero), weight: 10),
      TweenSequenceItem(
        tween: _glance(Offset.zero, const Offset(-2, -1)),
        weight: 5,
      ),
      TweenSequenceItem(tween: ConstantTween(const Offset(-2, -1)), weight: 8),
      TweenSequenceItem(
        tween: _glance(const Offset(-2, -1), Offset.zero),
        weight: 5,
      ),
      TweenSequenceItem(tween: ConstantTween(Offset.zero), weight: 60),
    ]).animate(_controller);
  }

  Animatable<Offset> _glance(Offset begin, Offset end) {
    return Tween<Offset>(
      begin: begin,
      end: end,
    ).chain(CurveTween(curve: Curves.easeInOut));
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final animationsDisabled = MediaQuery.of(context).disableAnimations;
    if (_animationsDisabled == animationsDisabled) return;

    _animationsDisabled = animationsDisabled;
    if (animationsDisabled) {
      _controller
        ..stop()
        ..value = 0;
    } else {
      _controller.repeat();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: widget.width,
      height: widget.height,
      child: Stack(
        fit: StackFit.expand,
        children: [
          SvgPicture.asset(
            'assets/branding/mascot-full-body-animation-base.svg',
            fit: BoxFit.fill,
          ),
          SvgPicture.asset(
            'assets/branding/mascot-full-body-animation-crest.svg',
            fit: BoxFit.fill,
          ),
          SvgPicture.asset(
            'assets/branding/mascot-full-body-animation-wings.svg',
            fit: BoxFit.fill,
          ),
          AnimatedBuilder(
            animation: _eyeOffset,
            child: SvgPicture.asset(
              'assets/branding/mascot-full-body-animation-eyes.svg',
              fit: BoxFit.fill,
            ),
            builder: (context, child) {
              return Transform.translate(
                key: const ValueKey('mascot-eyes'),
                offset: _eyeOffset.value,
                child: child,
              );
            },
          ),
          SvgPicture.asset(
            'assets/branding/mascot-full-body-animation-beak.svg',
            fit: BoxFit.fill,
          ),
        ],
      ),
    );
  }
}

@Preview(name: 'Animated mascot', group: 'Components', size: Size(240, 260))
Widget animatedMascotPreview() {
  return wrapAppPreview(
    const Scaffold(body: Center(child: AnimatedMascot())),
    locale: const Locale('en'),
  );
}
