import 'dart:io';
import 'dart:ui';
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:camera/camera.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/app_snackbar.dart';
import '../../../../core/providers/premium_provider.dart';
import '../../../task/data/task_model.dart';
import '../../../task/data/task_repository.dart';
import '../../../../core/l10n/app_strings.dart';

/// Camera Proof Screen — Locket-style rounded frame camera
/// Camera preview sits in a large rounded rectangle on black background.
/// Controls float below the frame, minimal and clean.
class CameraProofScreen extends ConsumerStatefulWidget {
  final TaskModel? task;
  final String? taskTitle;
  final String? senderName;

  const CameraProofScreen({
    super.key,
    this.task,
    this.taskTitle,
    this.senderName,
  });

  @override
  ConsumerState<CameraProofScreen> createState() => _CameraProofScreenState();
}

class _CameraProofScreenState extends ConsumerState<CameraProofScreen>
    with WidgetsBindingObserver {
  AppStrings get s => S(ref);
  CameraController? _controller;
  List<CameraDescription>? _cameras;
  bool _isCameraInitialized = false;
  bool _isRearCamera = true;
  FlashMode _flashMode = FlashMode.auto;
  XFile? _capturedImage;
  XFile? _capturedVideo;
  bool _isUploading = false;
  double _uploadProgress = 0.0;
  String? _errorMessage;
  bool _isVideoMode = false;
  bool _isRecording = false;
  int _recordingSeconds = 0;
  Timer? _recordingTimer;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _initializeCamera();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _controller?.dispose();
    _recordingTimer?.cancel();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (_controller == null || !_controller!.value.isInitialized) return;
    if (state == AppLifecycleState.inactive) {
      _controller?.dispose();
    } else if (state == AppLifecycleState.resumed) {
      _initializeCamera();
    }
  }

  Future<void> _initializeCamera() async {
    try {
      _cameras = await availableCameras();
      if (_cameras == null || _cameras!.isEmpty) {
        setState(() => _errorMessage = SG.cameraNotFound);
        return;
      }
      final camera =
          _isRearCamera
              ? _cameras!.firstWhere(
                (c) => c.lensDirection == CameraLensDirection.back,
                orElse: () => _cameras!.first,
              )
              : _cameras!.firstWhere(
                (c) => c.lensDirection == CameraLensDirection.front,
                orElse: () => _cameras!.first,
              );

      _controller = CameraController(
        camera,
        ResolutionPreset.high,
        enableAudio: _isVideoMode,
        imageFormatGroup: ImageFormatGroup.jpeg,
      );
      await _controller!.initialize();
      await _controller!.setFlashMode(_flashMode);
      if (mounted) {
        setState(() {
          _isCameraInitialized = true;
          _errorMessage = null;
        });
      }
    } catch (e) {
      if (mounted) setState(() => _errorMessage = SG.cameraError(e.toString()));
    }
  }

  Future<void> _switchCamera() async {
    setState(() {
      _isRearCamera = !_isRearCamera;
      _isCameraInitialized = false;
    });
    await _controller?.dispose();
    await _initializeCamera();
  }

  Future<void> _toggleFlash() async {
    if (_controller == null) return;
    FlashMode newMode;
    switch (_flashMode) {
      case FlashMode.off:
        newMode = FlashMode.auto;
      case FlashMode.auto:
        newMode = FlashMode.always;
      case FlashMode.always:
      case FlashMode.torch:
        newMode = FlashMode.off;
    }
    await _controller!.setFlashMode(newMode);
    setState(() => _flashMode = newMode);
  }

  IconData _getFlashIcon() => switch (_flashMode) {
    FlashMode.off => Icons.flash_off_rounded,
    FlashMode.auto => Icons.flash_auto_rounded,
    _ => Icons.flash_on_rounded,
  };

  Future<void> _capturePhoto() async {
    if (_controller == null || !_controller!.value.isInitialized) return;
    try {
      final XFile photo = await _controller!.takePicture();
      setState(() => _capturedImage = photo);
    } catch (e) {
      if (mounted) {
        AppSnackbar.showError(context, SG.cantTakePhoto(e.toString()));
      }
    }
  }

  Future<void> _toggleVideoMode() async {
    if (!_isVideoMode) {
      // Switching to video — check premium
      final allowed = await showPremiumGate(
        context,
        ref,
        feature: SG.videoProofFeature,
      );
      if (!allowed) return;
    }
    setState(() {
      _isVideoMode = !_isVideoMode;
      _isCameraInitialized = false;
    });
    await _controller?.dispose();
    await _initializeCamera();
  }

  Future<void> _startRecording() async {
    if (_controller == null || !_controller!.value.isInitialized) return;
    if (_isRecording) return;
    try {
      await _controller!.startVideoRecording();
      HapticFeedback.heavyImpact();
      setState(() {
        _isRecording = true;
        _recordingSeconds = 0;
      });
      _recordingTimer = Timer.periodic(const Duration(seconds: 1), (t) {
        if (_recordingSeconds >= 30) {
          _stopRecording();
          return;
        }
        setState(() => _recordingSeconds++);
      });
    } catch (e) {
      if (mounted) {
        AppSnackbar.showError(context, SG.videoRecordError(e.toString()));
      }
    }
  }

  Future<void> _stopRecording() async {
    if (_controller == null || !_isRecording) return;
    _recordingTimer?.cancel();
    try {
      final XFile video = await _controller!.stopVideoRecording();
      HapticFeedback.mediumImpact();
      setState(() {
        _isRecording = false;
        _capturedVideo = video;
      });
    } catch (e) {
      setState(() => _isRecording = false);
      if (mounted) {
        AppSnackbar.showError(context, SG.videoStopError(e.toString()));
      }
    }
  }

  Future<void> _uploadProof() async {
    final hasPhoto = _capturedImage != null;
    final hasVideo = _capturedVideo != null;
    if (!hasPhoto && !hasVideo) return;
    if (widget.task == null) {
      if (mounted) {
        AppSnackbar.showSuccess(context, SG.proofSentDone);
        context.go('/proof-success');
      }
      return;
    }

    setState(() {
      _isUploading = true;
      _uploadProgress = 0.0;
    });
    try {
      final isVideo = hasVideo;
      final ext = isVideo ? 'mp4' : 'jpg';
      final contentType = isVideo ? 'video/mp4' : 'image/jpeg';
      final filePath = isVideo ? _capturedVideo!.path : _capturedImage!.path;

      final storageRef = FirebaseStorage.instance
          .ref()
          .child('proofs')
          .child(widget.task!.id)
          .child(
            '${widget.task!.recipientId}_${widget.task!.senderId}_${DateTime.now().millisecondsSinceEpoch}.$ext',
          );
      final file = File(filePath);
      final uploadTask = storageRef.putFile(
        file,
        SettableMetadata(contentType: contentType),
      );
      uploadTask.snapshotEvents.listen((s) {
        if (mounted) {
          setState(() => _uploadProgress = s.bytesTransferred / s.totalBytes);
        }
      });
      final snapshot = await uploadTask;
      final downloadUrl = await snapshot.ref.getDownloadURL();
      final taskRepo = ref.read(taskRepositoryProvider);
      await taskRepo.markTaskDoneWithProof(
        widget.task!.id,
        downloadUrl,
        isVideoProof: isVideo,
      );
      if (mounted) {
        AppSnackbar.showSuccess(context, SG.proofSentDone);
        context.go('/proof-success');
      }
    } catch (e) {
      if (mounted) {
        AppSnackbar.showError(context, SG.uploadFailedMsg(e.toString()));
        setState(() => _isUploading = false);
      }
    }
  }

  void _retakePhoto() => setState(() {
    _capturedImage = null;
    _capturedVideo = null;
  });

  @override
  Widget build(BuildContext context) {
    final hasCaptured = _capturedImage != null || _capturedVideo != null;
    return Scaffold(
      backgroundColor: Colors.black,
      body: hasCaptured ? _buildPreviewView() : _buildCameraView(),
    );
  }

  // ═══════════════════════════════════════════
  //  CAMERA VIEW — Locket-style frame
  // ═══════════════════════════════════════════
  Widget _buildCameraView() {
    final mq = MediaQuery.of(context);
    final pad = mq.padding;

    return Column(
      children: [
        SizedBox(height: pad.top + 12),

        // ── Top row: close + flash ──
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _glassButton(Icons.close_rounded, () => context.pop()),
              _glassButton(_getFlashIcon(), _toggleFlash),
            ],
          ),
        ),

        const SizedBox(height: 16),

        // ── Task info (mini pill) ──
        _taskPill(),

        const SizedBox(height: 16),

        // ── Camera frame: 1:1 square, rounded rect (Locket-style) ──
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: AspectRatio(
            aspectRatio: 1,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(32),
              child: _cameraContent(),
            ),
          ),
        ),

        SizedBox(height: 24),

        // ── Bottom controls: flash label, shutter, flip ──
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 32),
          child: Column(
            children: [
              // Photo / Video toggle
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  GestureDetector(
                    onTap: _isVideoMode ? _toggleVideoMode : null,
                    child: Text(
                      s.photoLabel,
                      style: TextStyle(
                        color: !_isVideoMode ? Colors.white : Colors.white38,
                        fontWeight:
                            !_isVideoMode ? FontWeight.bold : FontWeight.normal,
                        fontSize: 14,
                      ),
                    ),
                  ),
                  SizedBox(width: 24),
                  GestureDetector(
                    onTap: !_isVideoMode ? _toggleVideoMode : null,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          SG.video,
                          style: TextStyle(
                            color: _isVideoMode ? Colors.white : Colors.white38,
                            fontWeight:
                                _isVideoMode
                                    ? FontWeight.bold
                                    : FontWeight.normal,
                            fontSize: 14,
                          ),
                        ),
                        if (!_isVideoMode && !ref.watch(isPremiumProvider))
                          Padding(
                            padding: const EdgeInsets.only(left: 4),
                            child: Icon(
                              Icons.workspace_premium,
                              color: AppColors.primary,
                              size: 14,
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              // Recording timer
              if (_isRecording)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.red.withValues(alpha: 0.8),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 8,
                          height: 8,
                          decoration: const BoxDecoration(
                            color: Colors.white,
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          '0:${_recordingSeconds.toString().padLeft(2, '0')} / 0:30',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  // Flash label
                  _controlLabel(
                    _getFlashIcon(),
                    _flashMode == FlashMode.off
                        ? s.flashOff
                        : _flashMode == FlashMode.auto
                        ? s.flashAuto
                        : s.flashOn,
                    _isRecording ? null : _toggleFlash,
                  ),
                  // Shutter
                  _shutterButton(),
                  // Flip
                  _controlLabel(
                    Icons.cameraswitch_rounded,
                    s.flip,
                    (_isCameraInitialized && !_isRecording)
                        ? _switchCamera
                        : null,
                  ),
                ],
              ),
            ],
          ),
        ),

        SizedBox(height: pad.bottom + 20),
      ],
    );
  }

  // ── Camera content (preview / error / loading) ──
  Widget _cameraContent() {
    if (_errorMessage != null) {
      return Container(
        color: const Color(0xFF1A1A2E),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.error_outline,
                size: 48,
                color: Colors.white.withValues(alpha: 0.4),
              ),
              const SizedBox(height: 12),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 32),
                child: Text(
                  _errorMessage!,
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.6),
                    fontSize: 14,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
              const SizedBox(height: 16),
              GestureDetector(
                onTap: _initializeCamera,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: AppColors.primary.withValues(alpha: 0.4),
                    ),
                  ),
                  child: Text(
                    s.retry,
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    }

    if (!_isCameraInitialized) {
      return Container(
        color: const Color(0xFF1A1A2E),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const CircularProgressIndicator(
                color: AppColors.primary,
                strokeWidth: 2.5,
              ),
              const SizedBox(height: 14),
              Text(
                s.startingCamera,
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.5),
                  fontSize: 13,
                ),
              ),
            ],
          ),
        ),
      );
    }

    // Live preview — fill the rounded frame
    return SizedBox.expand(
      child: FittedBox(
        fit: BoxFit.cover,
        child: SizedBox(
          width: _controller!.value.previewSize!.height,
          height: _controller!.value.previewSize!.width,
          child: CameraPreview(_controller!),
        ),
      ),
    );
  }

  // ── Task info pill ──
  Widget _taskPill() {
    final sender = widget.task?.senderName ?? widget.senderName ?? '';
    final content = widget.task?.content ?? widget.taskTitle ?? '';
    if (sender.isEmpty && content.isEmpty) return const SizedBox.shrink();

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 32),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.07),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.assignment_rounded,
            size: 14,
            color: Colors.white.withValues(alpha: 0.4),
          ),
          const SizedBox(width: 8),
          Flexible(
            child: Text(
              sender.isNotEmpty ? '$sender: $content' : content,
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.6),
                fontSize: 12.5,
                fontWeight: FontWeight.w500,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  // ── Shutter button — Locket style (photo tap / video long press) ──
  Widget _shutterButton() {
    final active = _isCameraInitialized;
    if (_isVideoMode) {
      // Video mode: tap to start/stop
      return GestureDetector(
        onTap:
            active ? (_isRecording ? _stopRecording : _startRecording) : null,
        child: Container(
          width: 76,
          height: 76,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(
              color:
                  _isRecording
                      ? Colors.red
                      : (active ? Colors.white : Colors.white.withValues(alpha: 0.2)),
              width: 4,
            ),
          ),
          padding: const EdgeInsets.all(4),
          child: Container(
            decoration: BoxDecoration(
              color:
                  _isRecording
                      ? Colors.red
                      : (active
                          ? Colors.red.withValues(alpha: 0.7)
                          : Colors.white.withValues(alpha: 0.15)),
              shape: BoxShape.circle,
            ),
            child:
                _isRecording
                    ? const Icon(
                      Icons.stop_rounded,
                      color: Colors.white,
                      size: 32,
                    )
                    : null,
          ),
        ),
      );
    }
    return GestureDetector(
      onTap: active ? _capturePhoto : null,
      child: Container(
        width: 76,
        height: 76,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(
            color: active ? Colors.white : Colors.white.withValues(alpha: 0.2),
            width: 4,
          ),
        ),
        padding: const EdgeInsets.all(4),
        child: Container(
          decoration: BoxDecoration(
            color: active ? Colors.white : Colors.white.withValues(alpha: 0.15),
            shape: BoxShape.circle,
          ),
        ),
      ),
    );
  }

  // ── Glass circle button ──
  Widget _glassButton(IconData icon, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
          child: Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
            ),
            child: Icon(icon, size: 18, color: Colors.white),
          ),
        ),
      ),
    );
  }

  // ── Control label (icon + text) ──
  Widget _controlLabel(IconData icon, String label, VoidCallback? onTap) {
    return GestureDetector(
      onTap: onTap,
      child: SizedBox(
        width: 56,
        height: 56,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 22,
              color:
                  onTap != null ? Colors.white : Colors.white.withValues(alpha: 0.3),
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w500,
                color:
                    onTap != null
                        ? Colors.white.withValues(alpha: 0.6)
                        : Colors.white.withValues(alpha: 0.2),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ═══════════════════════════════════════════
  //  PREVIEW VIEW — Same Locket frame with captured photo
  // ═══════════════════════════════════════════
  Widget _buildPreviewView() {
    final mq = MediaQuery.of(context);
    final pad = mq.padding;

    return Column(
      children: [
        SizedBox(height: pad.top + 12),

        // ── Top row: retake + "Done" badge ──
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _glassButton(
                Icons.arrow_back_rounded,
                _isUploading ? () {} : _retakePhoto,
              ),
              // Review badge — pink theme
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 7,
                ),
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppColors.primary.withValues(alpha: 0.3)),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 6,
                      height: 6,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: AppColors.primary,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      s.review,
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 16),

        // ── Task pill ──
        _taskPill(),

        const SizedBox(height: 16),

        // ── Photo/Video in 1:1 Locket frame ──
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: AspectRatio(
            aspectRatio: 1,
            child: Stack(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(32),
                  child: SizedBox.expand(
                    child:
                        _capturedVideo != null
                            ? Container(
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                  colors: [
                                    Color(0xFF1A1A2E),
                                    Color(0xFF16213E),
                                    Color(0xFF1A1A2E),
                                  ],
                                ),
                              ),
                              child: Center(
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    // Play-style circle
                                    Container(
                                      width: 90,
                                      height: 90,
                                      decoration: BoxDecoration(
                                        shape: BoxShape.circle,
                                        gradient: LinearGradient(
                                          begin: Alignment.topLeft,
                                          end: Alignment.bottomRight,
                                          colors: [
                                            AppColors.primary.withValues(alpha: 0.3),
                                            AppColors.primaryDark.withValues(alpha: 
                                              0.2,
                                            ),
                                          ],
                                        ),
                                        border: Border.all(
                                          color: AppColors.primary.withValues(alpha: 
                                            0.4,
                                          ),
                                          width: 2,
                                        ),
                                        boxShadow: [
                                          BoxShadow(
                                            color: AppColors.primary
                                                .withValues(alpha: 0.2),
                                            blurRadius: 20,
                                          ),
                                        ],
                                      ),
                                      child: Icon(
                                        Icons.play_arrow_rounded,
                                        color: Colors.white,
                                        size: 48,
                                      ),
                                    ),
                                    const SizedBox(height: 20),
                                    Text(
                                      s.videoRecordedLabel,
                                      style: TextStyle(
                                        color: Colors.white.withValues(alpha: 0.9),
                                        fontSize: 17,
                                        fontWeight: FontWeight.w600,
                                        letterSpacing: 0.3,
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                    Container(
                                      padding: EdgeInsets.symmetric(
                                        horizontal: 14,
                                        vertical: 5,
                                      ),
                                      decoration: BoxDecoration(
                                        color: AppColors.primary.withValues(alpha: 
                                          0.15,
                                        ),
                                        borderRadius: BorderRadius.circular(12),
                                        border: Border.all(
                                          color: AppColors.primary.withValues(alpha: 
                                            0.2,
                                          ),
                                        ),
                                      ),
                                      child: Text(
                                        '${_recordingSeconds}s',
                                        style: TextStyle(
                                          color: AppColors.primary,
                                          fontSize: 14,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            )
                            : Image.file(
                              File(_capturedImage!.path),
                              fit: BoxFit.cover,
                            ),
                  ),
                ),
                // Upload overlay — glassmorphic with animated progress
                if (_isUploading)
                  ClipRRect(
                    borderRadius: BorderRadius.circular(32),
                    child: BackdropFilter(
                      filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
                      child: AnimatedOpacity(
                        opacity: _isUploading ? 1.0 : 0.0,
                        duration: const Duration(milliseconds: 400),
                        curve: Curves.easeOut,
                        child: Container(
                          decoration: BoxDecoration(
                            color: Colors.black.withValues(alpha: 0.5),
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [
                                Colors.black.withValues(alpha: 0.4),
                                AppColors.primary.withValues(alpha: 0.08),
                                Colors.black.withValues(alpha: 0.5),
                              ],
                            ),
                          ),
                          child: Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                // Animated progress ring
                                TweenAnimationBuilder<double>(
                                  tween: Tween(begin: 0, end: _uploadProgress),
                                  duration: const Duration(milliseconds: 500),
                                  curve: Curves.easeOutCubic,
                                  builder: (context, value, _) {
                                    return Container(
                                      width: 88,
                                      height: 88,
                                      decoration: BoxDecoration(
                                        shape: BoxShape.circle,
                                        boxShadow: [
                                          BoxShadow(
                                            color: AppColors.primary
                                                .withValues(alpha: 0.25 * value),
                                            blurRadius: 30,
                                            spreadRadius: 5,
                                          ),
                                        ],
                                      ),
                                      child: Stack(
                                        alignment: Alignment.center,
                                        children: [
                                          // Background ring
                                          SizedBox(
                                            width: 80,
                                            height: 80,
                                            child: CircularProgressIndicator(
                                              value: 1.0,
                                              strokeWidth: 4,
                                              color: Colors.white.withValues(alpha: 
                                                0.08,
                                              ),
                                            ),
                                          ),
                                          // Progress ring
                                          SizedBox(
                                            width: 80,
                                            height: 80,
                                            child: CircularProgressIndicator(
                                              value: value,
                                              strokeWidth: 4,
                                              strokeCap: StrokeCap.round,
                                              color: AppColors.primary,
                                              backgroundColor:
                                                  Colors.transparent,
                                            ),
                                          ),
                                          // Center content
                                          Column(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              Icon(
                                                Icons.cloud_upload_rounded,
                                                color: AppColors.primary,
                                                size: 22,
                                              ),
                                              const SizedBox(height: 2),
                                              Text(
                                                '${(value * 100).toInt()}%',
                                                style: TextStyle(
                                                  color: Colors.white,
                                                  fontSize: 15,
                                                  fontWeight: FontWeight.w800,
                                                  letterSpacing: 0.5,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ],
                                      ),
                                    );
                                  },
                                ),
                                const SizedBox(height: 20),
                                // Label
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 16,
                                    vertical: 6,
                                  ),
                                  decoration: BoxDecoration(
                                    color: Colors.white.withValues(alpha: 0.08),
                                    borderRadius: BorderRadius.circular(20),
                                    border: Border.all(
                                      color: Colors.white.withValues(alpha: 0.06),
                                    ),
                                  ),
                                  child: Text(
                                    s.uploading,
                                    style: TextStyle(
                                      color: Colors.white.withValues(alpha: 0.8),
                                      fontSize: 13,
                                      fontWeight: FontWeight.w500,
                                      letterSpacing: 0.3,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),

        const Spacer(),

        const SizedBox(height: 24),

        // ── Bottom: Confirm button ──
        if (!_isUploading)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 32),
            child: GestureDetector(
              onTap: _uploadProof,
              child: Container(
                width: double.infinity,
                height: 56,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [AppColors.primary, AppColors.primaryDark],
                  ),
                  borderRadius: BorderRadius.circular(28),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.primary.withValues(alpha: 0.35),
                      blurRadius: 20,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.send_rounded, color: Colors.white, size: 20),
                    SizedBox(width: 10),
                    Text(
                      s.confirmSendProof,
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.5,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

        if (_isUploading) const SizedBox(height: 52),

        SizedBox(height: pad.bottom + 20),
      ],
    );
  }
}
