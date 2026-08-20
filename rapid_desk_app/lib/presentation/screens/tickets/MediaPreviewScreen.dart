import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:photo_view/photo_view.dart';
import 'package:video_player/video_player.dart';
import 'package:audioplayers/audioplayers.dart';

class MediaPreviewScreen extends StatefulWidget {
  final String url;
  final String type; // "image", "video", "audio"

  const MediaPreviewScreen({super.key, required this.url, required this.type});

  @override
  State<MediaPreviewScreen> createState() => _MediaPreviewScreenState();
}

class _MediaPreviewScreenState extends State<MediaPreviewScreen>
    with TickerProviderStateMixin {
  // Video Controllers
  VideoPlayerController? _videoController;
  bool _isControlsVisible = true;

  // Audio Controllers
  final AudioPlayer _audioPlayer = AudioPlayer();
  bool isAudioPlaying = false;
  Duration audioDuration = Duration.zero;
  Duration audioPosition = Duration.zero;

  // Animation Controllers
  late AnimationController _pulseController;
  late AnimationController _fadeController;
  late AnimationController _waveController;
  late Animation<double> _pulseAnimation;
  late Animation<double> _fadeAnimation;
  late Animation<double> _waveAnimation;
  late AnimationController _controlsFadeController;
  late Animation<double> _controlsFadeAnimation;

  static const Color _gold = Color(0xFFD4AF37);
  static const Color _goldLight = Color(0xFFEDD55A);
  static const Color _goldDim = Color(0xFF8C7422);
  static const Color _surface = Color(0xFF0E0E0F);
  static const Color _surfaceElevated = Color(0xFF1A1A1C);
  static const Color _surfaceCard = Color(0xFF232325);

  @override
  void initState() {
    super.initState();

    // Pulse animation for audio disc
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);
    _pulseAnimation = Tween<double>(begin: 1.0, end: 1.06).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );

    // Wave animation for audio bars
    _waveController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..repeat(reverse: true);
    _waveAnimation = CurvedAnimation(
      parent: _waveController,
      curve: Curves.easeInOut,
    );

    // Fade-in animation
    _fadeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    )..forward();
    _fadeAnimation = CurvedAnimation(
      parent: _fadeController,
      curve: Curves.easeOut,
    );

    // Video controls fade
    _controlsFadeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
      value: 1.0,
    );
    _controlsFadeAnimation = CurvedAnimation(
      parent: _controlsFadeController,
      curve: Curves.easeInOut,
    );

    if (widget.type == "video") {
      _initVideo();
    } else if (widget.type == "audio") {
      _initAudio();
    }
  }

  void _initVideo() {
    _videoController = VideoPlayerController.networkUrl(
      Uri.parse(widget.url),
      viewType: VideoViewType.platformView,
    )..initialize().then((_) {
        setState(() {});
        _videoController!.play();
        _scheduleHideControls();
      });
    _videoController!.addListener(() {
      if (mounted) setState(() {});
    });
  }

  void _scheduleHideControls() {
    Future.delayed(const Duration(seconds: 3), () {
      if (mounted && _videoController!.value.isPlaying) {
        _controlsFadeController.reverse();
        setState(() => _isControlsVisible = false);
      }
    });
  }

  void _toggleControlsVisibility() {
    setState(() => _isControlsVisible = !_isControlsVisible);
    if (_isControlsVisible) {
      _controlsFadeController.forward();
      _scheduleHideControls();
    } else {
      _controlsFadeController.reverse();
    }
  }

  void _initAudio() async {
    await _audioPlayer.setSourceUrl(widget.url);
    _audioPlayer.onDurationChanged
        .listen((d) => setState(() => audioDuration = d));
    _audioPlayer.onPositionChanged
        .listen((p) => setState(() => audioPosition = p));
    _audioPlayer.onPlayerStateChanged.listen((state) {
      if (mounted) {
        setState(() => isAudioPlaying = state == PlayerState.playing);
        if (state == PlayerState.playing) {
          _pulseController.repeat(reverse: true);
          _waveController.repeat(reverse: true);
        } else {
          _pulseController.stop();
          _waveController.stop();
        }
      }
    });
  }

  @override
  void dispose() {
    _pulseController.dispose();
    _fadeController.dispose();
    _waveController.dispose();
    _controlsFadeController.dispose();
    _videoController?.dispose();
    _audioPlayer.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _surface,
      extendBodyBehindAppBar: true,
      appBar: _buildAppBar(),
      body: FadeTransition(
        opacity: _fadeAnimation,
        child: _buildBody(),
      ),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      backgroundColor: Colors.transparent,
      elevation: 0,
      flexibleSpace: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xCC000000), Colors.transparent],
          ),
        ),
      ),
      iconTheme: const IconThemeData(color: Colors.white),
      leading: GestureDetector(
        onTap: () => Navigator.of(context).pop(),
        child: Container(
          margin: const EdgeInsets.only(left: 12, top: 8, bottom: 8),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.08),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.white.withOpacity(0.12), width: 1),
          ),
          child: const Icon(Icons.arrow_back_ios_new_rounded,
              size: 18, color: Colors.white),
        ),
      ),
      title: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(
              color: _gold.withOpacity(0.15),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: _gold.withOpacity(0.4), width: 1),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(_typeIcon(), size: 13, color: _gold),
                const SizedBox(width: 6),
                Text(
                  widget.type.toUpperCase(),
                  style: const TextStyle(
                    color: _gold,
                    fontSize: 11,
                    letterSpacing: 2.0,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      centerTitle: true,
    );
  }

  IconData _typeIcon() {
    switch (widget.type) {
      case "video":
        return Icons.videocam_rounded;
      case "audio":
        return Icons.headphones_rounded;
      default:
        return Icons.image_rounded;
    }
  }

  Widget _buildBody() {
    if (widget.type == "image") return _buildImagePreview();
    if (widget.type == "video") return _buildVideoPreview();
    if (widget.type == "audio") return _buildAudioPreview();
    return const Center(child: Text("Unknown Media"));
  }

  // ─────────────────────────────────────────────
  // IMAGE PREVIEW
  // ─────────────────────────────────────────────
  Widget _buildImagePreview() {
    return Stack(
      children: [
        PhotoView(
          imageProvider: CachedNetworkImageProvider(widget.url),
          minScale: PhotoViewComputedScale.contained,
          maxScale: PhotoViewComputedScale.covered * 2,
          backgroundDecoration: const BoxDecoration(color: _surface),
          loadingBuilder: (context, event) => Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                SizedBox(
                  width: 48,
                  height: 48,
                  child: CircularProgressIndicator(
                    color: _gold,
                    backgroundColor: _gold.withOpacity(0.1),
                    strokeWidth: 2,
                    value: event?.expectedTotalBytes != null
                        ? event!.cumulativeBytesLoaded /
                            event.expectedTotalBytes!
                        : null,
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  event?.expectedTotalBytes != null
                      ? '${((event!.cumulativeBytesLoaded / event.expectedTotalBytes!) * 100).toStringAsFixed(0)}%'
                      : 'Loading...',
                  style: TextStyle(
                      color: Colors.white.withOpacity(0.4),
                      fontSize: 13,
                      letterSpacing: 1),
                ),
              ],
            ),
          ),
        ),
        // Bottom hint overlay
        Positioned(
          bottom: 0,
          left: 0,
          right: 0,
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 20),
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.bottomCenter,
                end: Alignment.topCenter,
                colors: [Color(0xAA000000), Colors.transparent],
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.pinch_rounded,
                    size: 14, color: Colors.white.withOpacity(0.4)),
                const SizedBox(width: 6),
                Text(
                  'Pinch to zoom',
                  style: TextStyle(
                      color: Colors.white.withOpacity(0.4),
                      fontSize: 12,
                      letterSpacing: 0.5),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  // ─────────────────────────────────────────────
  // VIDEO PREVIEW
  // ─────────────────────────────────────────────
  Widget _buildVideoPreview() {
    if (_videoController == null || !_videoController!.value.isInitialized) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            SizedBox(
              width: 52,
              height: 52,
              child: CircularProgressIndicator(
                color: _gold,
                backgroundColor: _gold.withOpacity(0.1),
                strokeWidth: 2,
              ),
            ),
            const SizedBox(height: 18),
            Text('Preparing video...',
                style: TextStyle(
                    color: Colors.white.withOpacity(0.35),
                    fontSize: 13,
                    letterSpacing: 0.8)),
          ],
        ),
      );
    }

    return GestureDetector(
      onTap: _toggleControlsVisibility,
      child: Container(
        color: Colors.black,
        child: Stack(
          alignment: Alignment.center,
          children: [
            // Video player
            Center(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(20),
                child: Container(
                  constraints: const BoxConstraints(
                    maxHeight: 500,
                    maxWidth: double.infinity,
                  ),
                  color: Colors.black,
                  child: FittedBox(
                    fit: BoxFit.contain,
                    child: SizedBox(
                      width: _videoController!.value.size.width,
                      height: _videoController!.value.size.height,
                      child: VideoPlayer(_videoController!),
                    ),
                  ),
                ),
              ),
            ),

            // Controls overlay with fade
            FadeTransition(
              opacity: _controlsFadeAnimation,
              child: Container(
                color: Colors.black.withOpacity(0.35),
                child: Stack(
                  children: [
                    // Center play/pause button
                    Center(
                      child: GestureDetector(
                        onTap: () {
                          setState(() {
                            _videoController!.value.isPlaying
                                ? _videoController!.pause()
                                : _videoController!.play();
                          });
                          if (_videoController!.value.isPlaying) {
                            _scheduleHideControls();
                          }
                        },
                        child: Container(
                          width: 72,
                          height: 72,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: Colors.black.withOpacity(0.55),
                            border: Border.all(
                                color: Colors.white.withOpacity(0.35),
                                width: 1.5),
                            boxShadow: [
                              BoxShadow(
                                  color: _gold.withOpacity(0.25),
                                  blurRadius: 24,
                                  spreadRadius: 2)
                            ],
                          ),
                          child: Icon(
                            _videoController!.value.isPlaying
                                ? Icons.pause_rounded
                                : Icons.play_arrow_rounded,
                            size: 38,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),

                    // Bottom controls bar
                    Positioned(
                      bottom: 0,
                      left: 0,
                      right: 0,
                      child: Container(
                        padding: const EdgeInsets.fromLTRB(16, 20, 16, 24),
                        decoration: const BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.bottomCenter,
                            end: Alignment.topCenter,
                            colors: [Color(0xDD000000), Colors.transparent],
                          ),
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            // Time row
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  _formatDuration(
                                      _videoController!.value.position),
                                  style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                      letterSpacing: 0.5),
                                ),
                                Text(
                                  _formatDuration(
                                      _videoController!.value.duration),
                                  style: TextStyle(
                                      color: Colors.white.withOpacity(0.5),
                                      fontSize: 12,
                                      letterSpacing: 0.5),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            // Custom progress bar
                            ClipRRect(
                              borderRadius: BorderRadius.circular(4),
                              child: VideoProgressIndicator(
                                _videoController!,
                                allowScrubbing: true,
                                padding: EdgeInsets.zero,
                                colors: VideoProgressColors(
                                  playedColor: _gold,
                                  bufferedColor: Colors.white.withOpacity(0.2),
                                  backgroundColor:
                                      Colors.white.withOpacity(0.08),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ─────────────────────────────────────────────
  // AUDIO PREVIEW
  // ─────────────────────────────────────────────
  Widget _buildAudioPreview() {
    final progress = audioDuration.inSeconds > 0
        ? audioPosition.inSeconds / audioDuration.inSeconds
        : 0.0;

    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF111112), _surface],
        ),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 30),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // ── Disc with glow and pulse ──────────────────
          AnimatedBuilder(
            animation: _pulseAnimation,
            builder: (context, child) {
              return Transform.scale(
                scale: isAudioPlaying ? _pulseAnimation.value : 1.0,
                child: child,
              );
            },
            child: Container(
              height: 220,
              width: 220,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [Color(0xFF2A2A2C), Color(0xFF0A0A0B)],
                ),
                boxShadow: [
                  BoxShadow(
                    color: _gold.withOpacity(isAudioPlaying ? 0.35 : 0.1),
                    blurRadius: isAudioPlaying ? 60 : 25,
                    spreadRadius: isAudioPlaying ? 8 : 2,
                  ),
                  BoxShadow(
                    color: Colors.black.withOpacity(0.8),
                    blurRadius: 30,
                    offset: const Offset(0, 10),
                  ),
                ],
                border: Border.all(
                  color: _gold.withOpacity(isAudioPlaying ? 0.35 : 0.12),
                  width: 1.5,
                ),
              ),
              child: Stack(
                alignment: Alignment.center,
                children: [
                  // Outer ring
                  Container(
                    width: 200,
                    height: 200,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                          color: Colors.white.withOpacity(0.05), width: 12),
                    ),
                  ),
                  // Inner ring
                  Container(
                    width: 155,
                    height: 155,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                          color: Colors.white.withOpacity(0.04), width: 8),
                    ),
                  ),
                  // Center icon
                  Container(
                    width: 80,
                    height: 80,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: LinearGradient(
                        colors: [
                          _gold.withOpacity(0.25),
                          _gold.withOpacity(0.05)
                        ],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                    ),
                    child: Icon(
                      Icons.music_note_rounded,
                      size: 38,
                      color: _gold.withOpacity(0.9),
                    ),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 36),

          // ── Animated equalizer bars ──────────────────
          AnimatedBuilder(
            animation: _waveAnimation,
            builder: (context, _) {
              return Row(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: List.generate(7, (i) {
                  final heights = [12.0, 22.0, 32.0, 20.0, 28.0, 16.0, 24.0];
                  final animated = isAudioPlaying
                      ? heights[i] *
                          (0.5 +
                              0.5 *
                                  (i.isEven
                                      ? _waveAnimation.value
                                      : (1 - _waveAnimation.value)))
                      : 5.0;
                  return Container(
                    margin: const EdgeInsets.symmetric(horizontal: 3),
                    width: 4,
                    height: animated,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(2),
                      gradient: LinearGradient(
                        begin: Alignment.bottomCenter,
                        end: Alignment.topCenter,
                        colors: [_gold, _gold.withOpacity(0.3)],
                      ),
                    ),
                  );
                }),
              );
            },
          ),

          const SizedBox(height: 32),

          // ── Progress track card ──────────────────────
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: _surfaceCard,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: Colors.white.withOpacity(0.06)),
              boxShadow: [
                BoxShadow(
                    color: Colors.black.withOpacity(0.4),
                    blurRadius: 20,
                    offset: const Offset(0, 6)),
              ],
            ),
            child: Column(
              children: [
                // Time labels
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      _formatDuration(audioPosition),
                      style: const TextStyle(
                          color: _gold,
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.5),
                    ),
                    Text(
                      _formatDuration(audioDuration),
                      style: TextStyle(
                          color: Colors.white.withOpacity(0.3),
                          fontSize: 13,
                          letterSpacing: 0.5),
                    ),
                  ],
                ),
                const SizedBox(height: 12),

                // Scrub bar (custom track + thumb)
                SliderTheme(
                  data: SliderTheme.of(context).copyWith(
                    trackHeight: 3,
                    thumbShape:
                        const RoundSliderThumbShape(enabledThumbRadius: 7),
                    overlayShape:
                        const RoundSliderOverlayShape(overlayRadius: 16),
                    activeTrackColor: _gold,
                    inactiveTrackColor: Colors.white.withOpacity(0.08),
                    thumbColor: Colors.white,
                    overlayColor: _gold.withOpacity(0.2),
                  ),
                  child: Slider(
                    value: audioPosition.inSeconds.toDouble(),
                    max: audioDuration.inSeconds.toDouble() > 0
                        ? audioDuration.inSeconds.toDouble()
                        : 1.0,
                    onChanged: (v) async =>
                        await _audioPlayer.seek(Duration(seconds: v.toInt())),
                  ),
                ),

                const SizedBox(height: 4),

                // Linear progress bar below slider (visual accent)
                ClipRRect(
                  borderRadius: BorderRadius.circular(2),
                  child: LinearProgressIndicator(
                    value: progress.clamp(0.0, 1.0),
                    minHeight: 2,
                    backgroundColor: Colors.transparent,
                    valueColor:
                        AlwaysStoppedAnimation<Color>(_gold.withOpacity(0.35)),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 36),

          // ── Play / Pause button ──────────────────────
          GestureDetector(
            onTap: () =>
                isAudioPlaying ? _audioPlayer.pause() : _audioPlayer.resume(),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              curve: Curves.easeOut,
              height: 76,
              width: 76,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [_goldLight, _gold, _goldDim],
                ),
                boxShadow: [
                  BoxShadow(
                    color: _gold.withOpacity(isAudioPlaying ? 0.55 : 0.25),
                    blurRadius: isAudioPlaying ? 30 : 14,
                    spreadRadius: isAudioPlaying ? 3 : 0,
                  ),
                ],
              ),
              child: Icon(
                isAudioPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded,
                color: Colors.white,
                size: 40,
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _formatDuration(Duration d) {
    String minutes = d.inMinutes.toString().padLeft(2, '0');
    String seconds = (d.inSeconds % 60).toString().padLeft(2, '0');
    return "$minutes:$seconds";
  }
}
