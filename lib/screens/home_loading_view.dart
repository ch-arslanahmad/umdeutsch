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
            const _SkeletonBlock(width: 132, height: 12),
            const SizedBox(height: 14),
            const _SkeletonBlock(width: 246, height: 24),
            const SizedBox(height: 10),
            const _SkeletonBlock(width: 22, height: 12),
            const SizedBox(height: 16),
            const Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _SkeletonBlock(width: 118, height: 14),
                _SkeletonBlock(width: 92, height: 14),
              ],
            ),
            const SizedBox(height: 8),
            const _SkeletonBlock(width: double.infinity, height: 14),
            const SizedBox(height: 16),
            const _SkeletonBlock(width: 158, height: 22),
            const SizedBox(height: 12),
            Stack(
              children: [
                Positioned(
                  left: 17,
                  top: 18,
                  bottom: 18,
                  child: Container(width: 2, color: AppTheme.borderSubtle),
                ),
                const Column(
                  children: [
                    _LoadingLessonRow(),
                    SizedBox(height: 12),
                    _LoadingLessonRow(),
                    SizedBox(height: 12),
                    _LoadingLessonRow(isCurrent: true),
                    SizedBox(height: 12),
                    _LoadingLessonRow(),
                    SizedBox(height: 12),
                    _LoadingLessonRow(),
                  ],
                ),
              ],
            ),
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
        color: AppTheme.progressTrack,
        borderRadius: BorderRadius.circular(4),
      ),
    );
  }
}

class _LoadingLessonRow extends StatelessWidget {
  const _LoadingLessonRow({this.isCurrent = false});

  final bool isCurrent;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 36,
          child: Padding(
            padding: EdgeInsets.only(top: isCurrent ? 12 : 0),
            child: const _SkeletonMarker(),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: isCurrent
              ? Container(
                  constraints: const BoxConstraints(minHeight: 165),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppTheme.borderSubtle),
                  ),
                  child: const Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _SkeletonBlock(width: 102, height: 12),
                      SizedBox(height: 4),
                      _SkeletonBlock(width: 154, height: 22),
                      SizedBox(height: 4),
                      _SkeletonBlock(width: 206, height: 16),
                      SizedBox(height: 8),
                      _SkeletonBlock(width: double.infinity, height: 48),
                    ],
                  ),
                )
              : ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: 49),
                  child: Row(
                    children: [
                      const Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            _SkeletonBlock(width: 146, height: 18),
                            SizedBox(height: 4),
                            _SkeletonBlock(width: 88, height: 16),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      const _SkeletonMarker(size: 36),
                    ],
                  ),
                ),
        ),
      ],
    );
  }
}

class _SkeletonMarker extends StatelessWidget {
  const _SkeletonMarker({this.size = 36});

  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: const BoxDecoration(
        color: AppTheme.progressTrack,
        shape: BoxShape.circle,
      ),
    );
  }
}
