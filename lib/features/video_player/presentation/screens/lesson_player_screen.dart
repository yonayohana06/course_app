import 'dart:async';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:video_player/video_player.dart';
import 'package:chewie/chewie.dart';
import 'package:hugeicons/hugeicons.dart';

import '../../../../core/design_system/design_system.dart';
import '../../../../core/error/failure.dart';
import '../../../course/domain/entities/lesson.dart';
import '../../../course/presentation/widgets/error_state_view.dart';
import '../../../download/presentation/controllers/download_controller.dart';
import '../../../download/presentation/widgets/download_action_button.dart';
import '../../domain/entities/playback_checkpoint.dart';
import '../../domain/entities/player_state.dart';
import '../../../../routing/app_routes.dart';
import '../controllers/lesson_player_controller.dart';
import '../controllers/playback_checkpoint_controller.dart';
import '../widgets/lesson_playlist_panel.dart';
import '../widgets/lesson_playlist_sheet.dart';
import '../widgets/resume_playback_banner.dart';

class LessonPlayerScreen extends ConsumerStatefulWidget {
  final String courseId;
  final String lessonId;

  const LessonPlayerScreen({
    super.key,
    required this.courseId,
    required this.lessonId,
  });

  @override
  ConsumerState<LessonPlayerScreen> createState() => _LessonPlayerScreenState();
}

class _LessonPlayerScreenState extends ConsumerState<LessonPlayerScreen> {
  VideoPlayerController? _videoPlayerController;
  ChewieController? _chewieController;
  GlobalKey _chewieKey = GlobalKey();
  bool _isInitializingVideo = false;
  String? _videoError;
  String? _currentLoadedVideoUrl;

  PlaybackCheckpoint? _activeCheckpoint;
  bool _showResumeBanner = false;
  Timer? _bannerDismissTimer;
  int _lastSavedSeconds = 0;
  DateTime? _lastSaveTime;
  PlaybackCheckpointController? _checkpointController;

  @override
  void initState() {
    super.initState();
    _checkpointController = ref.read(
      playbackCheckpointControllerProvider.notifier,
    );
  }

  @override
  void dispose() {
    _disposeControllers();
    super.dispose();
  }

  void _disposeControllers() {
    _bannerDismissTimer?.cancel();
    if (_videoPlayerController != null) {
      _videoPlayerController!.removeListener(_onPlayerPositionChanged);
      if (_videoPlayerController!.value.isInitialized) {
        final pos = _videoPlayerController!.value.position.inSeconds;
        final dur = _videoPlayerController!.value.duration.inSeconds;
        _saveCurrentProgress(pos, dur);
      }
    }

    if (_chewieController != null) {
      if (_chewieController!.isFullScreen) {
        _chewieController!.exitFullScreen();
      }
      _chewieController?.pause();
      _chewieController?.dispose();
      _chewieController = null;
    }

    _videoPlayerController?.pause();
    _videoPlayerController?.dispose();
    _videoPlayerController = null;
    _currentLoadedVideoUrl = null;
  }

  void _onPlayerPositionChanged() {
    final controller = _videoPlayerController;
    if (controller == null || !controller.value.isInitialized) return;

    final positionSec = controller.value.position.inSeconds;
    final durationSec = controller.value.duration.inSeconds;
    if (durationSec <= 0) return;

    final now = DateTime.now();
    if (_lastSaveTime == null ||
        now.difference(_lastSaveTime!) >= const Duration(seconds: 3) ||
        !controller.value.isPlaying) {
      if ((positionSec - _lastSavedSeconds).abs() >= 2 ||
          !controller.value.isPlaying) {
        _lastSavedSeconds = positionSec;
        _lastSaveTime = now;
        _saveCurrentProgress(positionSec, durationSec);
      }
    }
  }

  void _saveCurrentProgress(int positionSec, int durationSec) {
    if (durationSec <= 0) return;
    final controller =
        _checkpointController ??
        (mounted
            ? ref.read(playbackCheckpointControllerProvider.notifier)
            : null);
    if (controller == null) return;

    if (positionSec >= durationSec - 10 ||
        (positionSec / durationSec) >= 0.95) {
      controller.clearCheckpoint(widget.lessonId);
    } else if (positionSec >= 5) {
      controller.saveCheckpoint(
        lessonId: widget.lessonId,
        positionSeconds: positionSec,
        totalDurationSeconds: durationSec,
      );
    }
  }

  void _startBannerDismissTimer() {
    _bannerDismissTimer?.cancel();
    _bannerDismissTimer = Timer(const Duration(seconds: 7), () {
      if (mounted && _showResumeBanner) {
        setState(() {
          _showResumeBanner = false;
        });
      }
    });
  }

  void _handleResumeCheckpoint() {
    if (_activeCheckpoint != null && _videoPlayerController != null) {
      _videoPlayerController!.seekTo(
        Duration(seconds: _activeCheckpoint!.positionSeconds),
      );
      _bannerDismissTimer?.cancel();
      if (mounted) {
        setState(() {
          _showResumeBanner = false;
        });
      }
    }
  }

  void _handleRestartCheckpoint() {
    if (_videoPlayerController != null) {
      _videoPlayerController!.seekTo(Duration.zero);
    }
    final controller =
        _checkpointController ??
        (mounted
            ? ref.read(playbackCheckpointControllerProvider.notifier)
            : null);
    controller?.clearCheckpoint(widget.lessonId);
    _bannerDismissTimer?.cancel();
    if (mounted) {
      setState(() {
        _showResumeBanner = false;
        _activeCheckpoint = null;
      });
    }
  }

  void _handleDismissCheckpoint() {
    _bannerDismissTimer?.cancel();
    if (mounted) {
      setState(() {
        _showResumeBanner = false;
      });
    }
  }

  bool _isOfflinePlayback = false;

  Future<void> _initializePlayer(String videoUrl, {String? localPath}) async {
    final identifier = localPath ?? videoUrl;
    if (_currentLoadedVideoUrl == identifier &&
        _videoPlayerController != null) {
      return;
    }
    _disposeControllers();
    _currentLoadedVideoUrl = identifier;

    if (!mounted) return;
    setState(() {
      _isInitializingVideo = true;
      _videoError = null;
    });

    try {
      final bool hasLocalFile =
          localPath != null && File(localPath).existsSync();
      final controller = hasLocalFile
          ? VideoPlayerController.file(File(localPath))
          : VideoPlayerController.networkUrl(
              Uri.parse(Uri.encodeFull(videoUrl.trim())),
            );
      await controller.initialize();

      if (!mounted) {
        await controller.dispose();
        return;
      }

      controller.addListener(_onPlayerPositionChanged);

      final checkpoint = ref.read(
        playbackCheckpointControllerProvider,
      )[widget.lessonId];
      if (checkpoint != null && checkpoint.hasValidCheckpoint) {
        _activeCheckpoint = checkpoint;
        _showResumeBanner = true;
        _startBannerDismissTimer();
      } else {
        _activeCheckpoint = null;
        _showResumeBanner = false;
      }

      final chewie = ChewieController(
        videoPlayerController: controller,
        autoPlay: true,
        looping: false,
        aspectRatio: 16 / 9,
        allowFullScreen: true,
        allowMuting: true,
        showControls: true,
        deviceOrientationsOnEnterFullScreen: const [
          DeviceOrientation.landscapeLeft,
          DeviceOrientation.landscapeRight,
        ],
        deviceOrientationsAfterFullScreen: const [
          DeviceOrientation.portraitUp,
          DeviceOrientation.portraitDown,
          DeviceOrientation.landscapeLeft,
          DeviceOrientation.landscapeRight,
        ],
        placeholder: Container(
          color: Colors.black,
          child: const Center(
            child: CircularProgressIndicator(color: Colors.white),
          ),
        ),
        errorBuilder: (context, errorMessage) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.base),
              child: Text(
                'Gagal memutar video: $errorMessage',
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.white, fontSize: 13),
              ),
            ),
          );
        },
      );

      _chewieKey = GlobalKey();
      setState(() {
        _videoPlayerController = controller;
        _chewieController = chewie;
        _isInitializingVideo = false;
        _isOfflinePlayback = hasLocalFile;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isInitializingVideo = false;
        _videoError = 'Gagal memuat video stream: Terjadi kendala koneksi atau URL tidak valid.';
      });
    }
  }

  void _navigateToLesson(String lessonId) {
    context.go(AppRoutes.lessonPlayer(widget.courseId, lessonId));
  }

  @override
  Widget build(BuildContext context) {
    final param = LessonPlayerParam(
      courseId: widget.courseId,
      lessonId: widget.lessonId,
    );
    final lessonAsync = ref.watch(lessonDetailProvider(param));
    final downloadItem = ref.watch(
      lessonDownloadStateProvider(widget.lessonId),
    );
    final String? localPath = downloadItem?.isCompleted == true
        ? downloadItem?.localPath
        : null;

    // Listen to changes in lesson state to trigger video player initialization cleanly
    ref.listen(lessonDetailProvider(param), (previous, next) {
      final nextLesson = next.value?.currentLesson;
      if (nextLesson != null) {
        _initializePlayer(nextLesson.videoUrl, localPath: localPath);
      }
    });

    // Automatically transition to offline playback if download completes while viewing,
    // and turn off offline indicator if download is deleted.
    ref.listen(lessonDownloadStateProvider(widget.lessonId), (previous, next) {
      if (previous?.isCompleted != true &&
          next?.isCompleted == true &&
          next?.localPath != null) {
        final currentLesson = lessonAsync.value?.currentLesson;
        if (currentLesson != null) {
          _initializePlayer(currentLesson.videoUrl, localPath: next!.localPath);
        }
      } else if (previous?.isCompleted == true && next?.isCompleted != true) {
        if (mounted && _isOfflinePlayback) {
          setState(() {
            _isOfflinePlayback = false;
          });
        }
      }
    });

    final bool useSplitView = context.useSplitView;
    final bool isCompactH = context.isCompactHeight;

    return Scaffold(
      appBar: AppBar(
        toolbarHeight: isCompactH ? 48.0 : kToolbarHeight,
        title: Text(
          lessonAsync.value?.currentLesson?.title ?? 'Pemutar Video',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: AppTypography.heading3,
        ),
        leading: IconButton(
          icon: const Icon(HugeIcons.strokeRoundedArrowLeft01),
          onPressed: () {
            if (context.canPop()) {
              context.pop();
            } else {
              context.go(AppRoutes.courseDetail(widget.courseId));
            }
          },
        ),
        actions: [
          // Show playlist action button when sidebar playlist is not visible
          if (lessonAsync.value?.course != null && !useSplitView)
            IconButton(
              key: const Key('lesson_player_playlist_button'),
              icon: const Icon(HugeIcons.strokeRoundedPlayList),
              tooltip: 'Daftar Materi',
              onPressed: () {
                showModalBottomSheet(
                  context: context,
                  isScrollControlled: true,
                  builder: (ctx) => LessonPlaylistSheet(
                    lessons: lessonAsync.value!.course!.lessons,
                    activeLessonId: widget.lessonId,
                    onSelectLesson: (selected) {
                      _navigateToLesson(selected.id);
                    },
                  ),
                );
              },
            ),
        ],
      ),
      body: SafeArea(
        top: false,
        left: true,
        right: true,
        bottom: true,
        child: lessonAsync.when(
          loading: () =>
              const AppLoadingIndicator(message: 'Memuat data materi...'),
          error: (err, _) {
            final message = err is Failure
                ? err.message
                : err.toString().replaceAll('Exception: ', '');
            return ErrorStateView(
              message: message,
              onRetry: () => ref.refresh(lessonDetailProvider(param)),
            );
          },
          data: (playerState) {
            final lesson = playerState.currentLesson;
            if (lesson == null) {
              return const Center(child: Text('Materi tidak ditemukan'));
            }

            // Initial load for video player
            final String expectedIdentifier = localPath ?? lesson.videoUrl;
            if (_videoPlayerController == null &&
                !_isInitializingVideo &&
                _videoError == null &&
                _currentLoadedVideoUrl != expectedIdentifier) {
              WidgetsBinding.instance.addPostFrameCallback((_) {
                if (mounted) {
                  _initializePlayer(lesson.videoUrl, localPath: localPath);
                }
              });
            }

            if (useSplitView) {
              return _buildWideLayout(
                lesson,
                playerState,
                localPath: localPath,
              );
            }

            return _buildCompactLayout(
              lesson,
              playerState,
              localPath: localPath,
            );
          },
        ),
      ),
    );
  }

  /// Single-column layout optimized for mobile screens and tablet portrait
  Widget _buildCompactLayout(
    Lesson lesson,
    LessonPlayerState playerState, {
    String? localPath,
  }) {
    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 800),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildVideoViewport(lesson, localPath: localPath),
              Padding(
                padding: AppSpacing.paddingCard,
                child: _buildLessonDetails(lesson, playerState),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Two-column layout for wide screens, tablets, and phones in landscape
  Widget _buildWideLayout(
    Lesson lesson,
    LessonPlayerState playerState, {
    String? localPath,
  }) {
    final bool isCompactH = context.isCompactHeight;
    // Balanced 58/42 flex on compact landscape (iPhone) gives ample room for playlist titles,
    // while 65/35 is used on spacious tablet/desktop displays.
    final int leftFlex = isCompactH ? 58 : 65;
    final int rightFlex = isCompactH ? 42 : 35;

    final double horizontalPadding = isCompactH
        ? AppSpacing.sm
        : context.responsiveValue<double>(
            compact: AppSpacing.base,
            medium: AppSpacing.xl,
            expanded: AppSpacing.xxl,
          );
    final double verticalPadding = isCompactH ? AppSpacing.xs : AppSpacing.base;
    final double columnSpacing = isCompactH ? AppSpacing.sm : AppSpacing.base;

    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: const BoxConstraints(
          maxWidth: AppBreakpoints.maxContentWidth,
        ),
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: horizontalPadding,
            vertical: verticalPadding,
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Left Column: Video player viewport & lesson info
              Expanded(
                flex: leftFlex,
                child: SingleChildScrollView(
                  child: Card(
                    clipBehavior: Clip.antiAlias,
                    shape: RoundedRectangleBorder(
                      borderRadius: AppRadius.borderLg,
                      side: BorderSide(color: context.borderColor),
                    ),
                    elevation: 0,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildVideoViewport(lesson, localPath: localPath),
                        Padding(
                          padding: isCompactH
                              ? const EdgeInsets.all(AppSpacing.md)
                              : AppSpacing.paddingCard,
                          child: _buildLessonDetails(lesson, playerState),
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              SizedBox(width: columnSpacing),

              // Right Column: In-place Lesson Playlist Sidebar
              if (playerState.course != null)
                Expanded(
                  flex: rightFlex,
                  child: SingleChildScrollView(
                    child: LessonPlaylistPanel(
                      lessons: playerState.course!.lessons,
                      activeLessonId: widget.lessonId,
                      onSelectLesson: (selected) {
                        _navigateToLesson(selected.id);
                      },
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildVideoViewport(Lesson lesson, {String? localPath}) {
    return AspectRatio(
      aspectRatio: 16 / 9,
      child: Container(
        color: Colors.black,
        child: Stack(
          children: [
            Positioned.fill(
              child: _videoError != null
                  ? Center(
                      child: Padding(
                        padding: const EdgeInsets.all(AppSpacing.base),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(
                              HugeIcons.strokeRoundedAlertCircle,
                              color: AppColors.error,
                              size: 36,
                            ),
                            AppSpacing.verticalSm,
                            Text(
                              _videoError!,
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 12,
                              ),
                            ),
                            AppSpacing.verticalMd,
                            AppButton(
                              label: 'Coba Lagi',
                              icon: HugeIcons.strokeRoundedRefresh,
                              onPressed: () => _initializePlayer(
                                lesson.videoUrl,
                                localPath: localPath,
                              ),
                            ),
                          ],
                        ),
                      ),
                    )
                  : _isInitializingVideo || _chewieController == null
                  ? const Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          CircularProgressIndicator(color: Colors.white),
                          AppSpacing.verticalMd,
                          Text(
                            'Menyiapkan pemutar video...',
                            style: TextStyle(
                              color: Colors.white70,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    )
                  : Chewie(key: _chewieKey, controller: _chewieController!),
            ),
            if (_activeCheckpoint != null && _showResumeBanner)
              Positioned(
                bottom: 8,
                left: 8,
                right: 8,
                child: ResumePlaybackBanner(
                  checkpoint: _activeCheckpoint!,
                  onResume: _handleResumeCheckpoint,
                  onRestart: _handleRestartCheckpoint,
                  onDismiss: _handleDismissCheckpoint,
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildLessonDetails(Lesson lesson, LessonPlayerState playerState) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Order & Duration Row
        Row(
          children: [
            AppBadge(
              label: 'Materi #${lesson.order}',
              backgroundColor: AppColors.primary.withValues(alpha: 0.1),
              textColor: AppColors.primary,
              borderRadius: AppRadius.borderSm,
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.sm,
                vertical: AppSpacing.xxs,
              ),
            ),
            AppSpacing.horizontalSm,
            const Icon(
              HugeIcons.strokeRoundedClock01,
              size: 14,
              color: AppColors.textSecondaryLight,
            ),
            AppSpacing.horizontalXxs,
            Text(lesson.duration, style: AppTypography.labelSmall),
            if (_isOfflinePlayback) ...[
              AppSpacing.horizontalXs,
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: AppColors.success.withValues(alpha: 0.12),
                  borderRadius: AppRadius.borderXs,
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      HugeIcons.strokeRoundedCheckmarkCircle02,
                      size: 12,
                      color: AppColors.success,
                    ),
                    SizedBox(width: 3),
                    Text(
                      'Offline',
                      style: TextStyle(
                        fontSize: 10,
                        color: AppColors.success,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ],
            const Spacer(),
            DownloadActionButton(lesson: lesson),
          ],
        ),
        AppSpacing.verticalSm,
        Text(
          lesson.title,
          style: AppTypography.heading2.copyWith(fontSize: 18),
        ),
        AppSpacing.verticalBase,

        // Next / Previous navigation buttons
        Row(
          children: [
            Expanded(
              child: AppButton.outline(
                icon: HugeIcons.strokeRoundedPrevious,
                label: 'Sebelumnya',
                onPressed: playerState.hasPreviousLesson
                    ? () {
                        _navigateToLesson(playerState.previousLesson!.id);
                      }
                    : null,
              ),
            ),
            AppSpacing.horizontalMd,
            Expanded(
              child: AppButton(
                icon: HugeIcons.strokeRoundedNext,
                label: 'Berikutnya',
                onPressed: playerState.hasNextLesson
                    ? () {
                        _navigateToLesson(playerState.nextLesson!.id);
                      }
                    : null,
              ),
            ),
          ],
        ),

        AppSpacing.verticalLg,
        Divider(color: context.borderColor),
        AppSpacing.verticalMd,

        // Summary
        const Text('Ringkasan Materi', style: AppTypography.heading3),
        AppSpacing.verticalSm,
        Text(
          lesson.summary,
          style: AppTypography.bodyMedium.copyWith(height: 1.5),
        ),
      ],
    );
  }
}
