import 'dart:io';
import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';
import 'package:chewie/chewie.dart';

class VideoOverlay extends StatefulWidget {
  final String assetPath;
  final VoidCallback onVideoFinished;

  const VideoOverlay({
    super.key,
    required this.assetPath,
    required this.onVideoFinished,
  });

  @override
  State<VideoOverlay> createState() => _VideoOverlayState();
}

class _VideoOverlayState extends State<VideoOverlay> {
  late VideoPlayerController _videoPlayerController;
  ChewieController? _chewieController;
  bool _isError = false;

  @override
  void initState() {
    super.initState();
    _initializeVideo();
  }

  Future<void> _initializeVideo() async {
    try {
      // Use asset directly
      _videoPlayerController = VideoPlayerController.asset(widget.assetPath);

      await _videoPlayerController.initialize();

      // Mute video audio to prevent sound during cinematics
      await _videoPlayerController.setVolume(0.0);

      _chewieController = ChewieController(
        videoPlayerController: _videoPlayerController,
        autoPlay: true,
        looping: false,
        showControls: false, // Hide controls for cinematic feel
        allowFullScreen: false,
        aspectRatio: _videoPlayerController.value.aspectRatio,
      );

      _videoPlayerController.addListener(() {
        if (_videoPlayerController.value.position >=
            _videoPlayerController.value.duration) {
          widget.onVideoFinished();
        }
      });

      setState(() {});
    } catch (e) {
      print("Error initializing video: $e");
      setState(() {
        _isError = true;
      });
      // If error, skip video after short delay
      Future.delayed(const Duration(seconds: 2), widget.onVideoFinished);
    }
  }

  @override
  void dispose() {
    _videoPlayerController.dispose();
    _chewieController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_isError) {
      return Container(
        color: Colors.black,
        child: const Center(
          child: Text(
            'Error loading cinematic...',
            style: TextStyle(color: Colors.white),
          ),
        ),
      );
    }

    if (_chewieController != null &&
        _chewieController!.videoPlayerController.value.isInitialized) {
      return Container(
        color: Colors.black,
        child: Center(
          child: AspectRatio(
            aspectRatio: _videoPlayerController.value.aspectRatio,
            child: Chewie(controller: _chewieController!),
          ),
        ),
      );
    } else {
      return Container(
        color: Colors.black,
        child: const Center(
          child: CircularProgressIndicator(color: Colors.redAccent),
        ),
      );
    }
  }
}
