part of 'home_screen.dart';

class _HomeLoadingView extends StatelessWidget {
  const _HomeLoadingView();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const _HomeHeaderSkeleton(),
      bottomNavigationBar: const MainBottomNavigation(
        selectedDestination: MainDestination.home,
      ),
      body: const _HomeSkeleton(),
    );
  }
}

class _HomeHeaderSkeleton extends StatelessWidget
    implements PreferredSizeWidget {
  const _HomeHeaderSkeleton();

  @override
  Size get preferredSize => const Size.fromHeight(60);

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      child: SizedBox(
        height: 60,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            children: [
              const _SkeletonBlock(width: 32, height: 24),
              const SizedBox(width: 12),
              const Expanded(child: _SkeletonBlock(width: 120, height: 18)),
              const SizedBox(width: 12),
              const _SkeletonBlock(width: 48, height: 32),
              const SizedBox(width: 8),
              const _SkeletonBlock(width: 48, height: 24),
            ],
          ),
        ),
      ),
    );
  }
}

class _HomeSkeleton extends StatelessWidget {
  const _HomeSkeleton();

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const _SkeletonBlock(width: 160, height: 20),
            const SizedBox(height: 4),
            const _SkeletonBlock(width: 250, height: 36),
            const SizedBox(height: 4),
            const _SkeletonBlock(width: 24, height: 24),
            const SizedBox(height: 20),
            const Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _SkeletonBlock(width: 120, height: 20),
                _SkeletonBlock(width: 110, height: 20),
              ],
            ),
            const SizedBox(height: 8),
            const _SkeletonBlock(width: double.infinity, height: 14),
            const SizedBox(height: 16),
            const _SkeletonBlock(width: 180, height: 28),
            const SizedBox(height: 12),
            const _SkeletonBlock(width: double.infinity, height: 142),
            const SizedBox(height: 8),
            const _SkeletonBlock(width: double.infinity, height: 52),
            const SizedBox(height: 8),
            const _SkeletonBlock(width: double.infinity, height: 52),
            const SizedBox(height: 8),
            const _SkeletonBlock(width: double.infinity, height: 52),
            const SizedBox(height: 8),
            const _SkeletonBlock(width: double.infinity, height: 52),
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
        color: AppTheme.actionDisabled,
        borderRadius: BorderRadius.circular(12),
      ),
    );
  }
}
