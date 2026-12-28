part of 'home_screen.dart';

class _HomeLoadingView extends StatelessWidget {
  const _HomeLoadingView();

  @override
  Widget build(BuildContext context) {
    return const Scaffold(body: _HomeSkeleton());
  }
}

class _HomeSkeleton extends StatelessWidget {
  const _HomeSkeleton();

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _SkeletonBlock(width: 120, height: 18),
            SizedBox(height: 12),
            _SkeletonBlock(width: 250, height: 36),
            SizedBox(height: 28),
            _SkeletonBlock(width: double.infinity, height: 14),
            SizedBox(height: 28),
            _SkeletonBlock(width: 180, height: 28),
            SizedBox(height: 16),
            _SkeletonBlock(width: double.infinity, height: 180),
          ],
        ),
      ),
    );
  }
}

class _SkeletonBlock extends StatelessWidget {
  const _SkeletonBlock({required this.width, required this.height});

  final double width;
  final double height;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: const Color(0xFFE1E7DF),
        borderRadius: BorderRadius.circular(8),
      ),
    );
  }
}
