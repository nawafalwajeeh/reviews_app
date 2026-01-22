import 'dart:io';
import 'package:flutter/material.dart';
import 'package:video_editor/video_editor.dart';
import 'package:reviews_app/utils/constants/colors.dart';
import 'package:iconsax/iconsax.dart';

import '../../../../localization/app_localizations.dart';

class VideoEditorScreen extends StatefulWidget {
  final File file;

  const VideoEditorScreen({super.key, required this.file});

  @override
  State<VideoEditorScreen> createState() => _VideoEditorScreenState();
}

class _VideoEditorScreenState extends State<VideoEditorScreen> {
  late final VideoEditorController _controller;
  final double _height = 60;
  bool _exported = false;
  String _exportText = "";

  @override
  void initState() {
    super.initState();
    _controller = VideoEditorController.file(
      widget.file,
      minDuration: const Duration(seconds: 1),
      // maxDuration: const Duration(seconds: 60), // Limit to 60s clips
      maxDuration: const Duration(minutes: 5), // Limit to 60s clips
    );
    _controller
        .initialize()
        .then((_) {
          setState(() {});
        })
        .catchError((error) {
          debugPrint('Error initializing video editor: $error');
          Navigator.pop(context);
        });
  }

  @override
  void dispose() {
    // _exportText = "Exporting video...";
    _exportText = txt.exportingVideo;
    _controller.dispose();
    super.dispose();
  }

  Future<void> _exportVideo() async {
    setState(() => _exported = true);

    // For now, we will just return the start and end values to the previous screen
    // and handle the actual ffmpeg trimming there, OR return the original file
    // if we can't implement complex trimming without ffmpeg.

    // Ideally use ffmpeg here. But to keep it "Simple", we might rely on the
    // controller's range.

    // Since 'video_compress' doesn't support easy time-range trimming out of box
    // (it usually compresses the whole file), we will just return the original file
    // BUT with the trim bounds.

    // However, the PlaceController needs a File.
    // Let's implement a 'mock' export that just passes the file back
    // IF we don't have ffmpeg.

    // Users requested "Clip the images and cut the videos".
    // "Cut" implies effective trimming.
    // We will return the values and use `video_compress` or similar logic in Controller.

    final start = _controller.startTrim;
    final end = _controller.endTrim;

    Navigator.pop(context, {
      'file': widget.file,
      'start': start,
      'end': end,
      'shouldTrim': true,
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        iconTheme: const IconThemeData(color: Colors.white),
        // title: const Text("Trim Video", style: TextStyle(color: Colors.white)),
        title: Text(txt.trimVideo, style: TextStyle(color: Colors.white)),
        actions: [
          TextButton(
            onPressed: _exported ? null : _exportVideo,
            child: Text(
              // "Done",
              txt.done,
              style: TextStyle(color: AppColors.primaryColor),
            ),
          ),
        ],
      ),
      body: _controller.initialized
          ? SafeArea(
              child: Stack(
                children: [
                  Column(
                    children: [
                      // Video Player
                      Expanded(
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            CropGridViewer.preview(controller: _controller),
                            AnimatedBuilder(
                              animation: _controller.video,
                              builder: (_, _) => AnimatedOpacity(
                                opacity: _controller.isPlaying ? 0 : 1,
                                duration: const Duration(milliseconds: 300),
                                child: GestureDetector(
                                  onTap: _controller.video.play,
                                  child: Container(
                                    decoration: const BoxDecoration(
                                      color: Colors.black26,
                                      shape: BoxShape.circle,
                                    ),
                                    padding: const EdgeInsets.all(20),
                                    child: const Icon(
                                      Iconsax.play,
                                      size: 40,
                                      color: Colors.white,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),

                      // Trimmer
                      Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 20),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  _formatDuration(_controller.startTrim),
                                  style: const TextStyle(color: Colors.white),
                                ),
                                Text(
                                  _formatDuration(_controller.endTrim),
                                  style: const TextStyle(color: Colors.white),
                                ),
                              ],
                            ),
                          ),
                          Container(
                            height: _height,
                            margin: const EdgeInsets.all(20),
                            child: TrimSlider(
                              controller: _controller,
                              height: _height,
                              horizontalMargin: _height / 4,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            )
          : const Center(
              child: CircularProgressIndicator(color: AppColors.primaryColor),
            ),
    );
  }

  String _formatDuration(Duration duration) {
    return "${duration.inMinutes.toString().padLeft(2, '0')}:${duration.inSeconds.remainder(60).toString().padLeft(2, '0')}";
  }
}
