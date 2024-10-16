import 'dart:io';
import 'package:auth_manager/features/login/login_screen.dart';
import 'package:auth_manager/service/fb_auth/fb_auth.dart';
import 'package:auth_manager/service/firebase/firebase_auth.dart';
import 'package:auth_manager/service/google_auth/google_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:image_cropper/image_cropper.dart';
import 'package:image_picker/image_picker.dart';
import 'package:video_player/video_player.dart';

class FeedScreen extends StatefulWidget {
  final String user;
  String? profileImage;
  FeedScreen({super.key, required this.user, this.profileImage});

  @override
  State<FeedScreen> createState() => _FeedScreenState();
}

class _FeedScreenState extends State<FeedScreen> {
  final FirebaseAuthService authService = FirebaseAuthService();

  final GoogleAUthService googleAUthService = GoogleAUthService();

  final FacebookAuthService facebookAuthService = FacebookAuthService();

  File? _image;
  File? _video;

  final ImagePicker picker = ImagePicker();

  Future<void> pickImage(ImageSource source) async {
    final pickedFile = await picker.pickImage(source: source);
    if (pickedFile != null) {
      try {
        File? croppedFile = await _cropImage(pickedFile.path);
        setState(() {
          _image = croppedFile ?? File(pickedFile.path);
        });
      } catch (e) {
        if (kDebugMode) {
          print('Cropping error $e');
        }
      }
    } else {
      if (kDebugMode) {
        print('No Image Selected');
      }
    }
  }

  Future<File?> _cropImage(String imagePath) async {
    CroppedFile? croppedFile = await ImageCropper().cropImage(
      sourcePath: imagePath,
      uiSettings: [
        AndroidUiSettings(
          toolbarTitle: 'Crop Image',
          toolbarColor: Colors.deepOrange,
          toolbarWidgetColor: Colors.white,
          initAspectRatio: CropAspectRatioPreset.original,
          lockAspectRatio: false,
          aspectRatioPresets: [
            CropAspectRatioPreset.square,
            CropAspectRatioPreset.ratio3x2,
            CropAspectRatioPreset.original,
            CropAspectRatioPreset.ratio4x3,
            CropAspectRatioPreset.ratio16x9,
          ],
        ),
        IOSUiSettings(
          minimumAspectRatio: 1.0,
        ),
      ],
    );

    if (croppedFile != null) {
      return File(croppedFile.path);
    }
    return null;
  }

  Future<void> pickVideo(ImageSource source) async {
    final pickedFile = await picker.pickVideo(source: source);
    setState(() {
      if (pickedFile != null) {
        _video = File(pickedFile.path);
      } else {
        if (kDebugMode) {
          print('No Image Selected');
        }
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        actions: [
          Row(
            children: [
              widget.profileImage != null
                  ? CircleAvatar(
                      radius: 20,
                      backgroundImage: NetworkImage(widget.profileImage!),
                    )
                  : const SizedBox(),
              const SizedBox(
                width: 5,
              ),
              Text(widget.user),
              const SizedBox(
                width: 5,
              ),
              IconButton(
                onPressed: () async {
                  try {
                    await authService.signOut();
                    await googleAUthService.signOut();
                    await facebookAuthService.logout();
                    Future.delayed(const Duration(seconds: 3), () {
                      Navigator.of(context, rootNavigator: true)
                          .pushReplacement(
                        MaterialPageRoute(
                          builder: (_) => const LoginScreen(),
                        ),
                      );
                      Fluttertoast.showToast(
                        msg: "Logout Succesfull",
                        toastLength: Toast.LENGTH_LONG,
                        gravity: ToastGravity.SNACKBAR,
                        backgroundColor: Colors.black54,
                        textColor: Colors.white,
                        fontSize: 14.0,
                      );
                    });
                  } catch (e) {
                    // return null;
                  }
                },
                icon: const Icon(Icons.logout),
              )
            ],
          )
        ],
        title: const Text('Home'),
      ),
      body: Container(
        padding: const EdgeInsets.all(16),
        height: double.infinity,
        width: double.infinity,
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Column(
                children: [
                  const Text(
                    'Pick an Image',
                  ),
                  Container(
                    height: 170,
                    width: 170,
                    decoration: BoxDecoration(
                      border: Border.all(),
                      image: _image != null
                          ? DecorationImage(
                              image: FileImage(_image!), fit: BoxFit.fill)
                          : null,
                    ),
                  ),
                  const SizedBox(
                    height: 10,
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      ElevatedButton(
                        onPressed: () {
                          pickImage(ImageSource.gallery);
                        },
                        child: const Text('Gallery'),
                      ),
                      ElevatedButton(
                        onPressed: () {
                          pickImage(ImageSource.camera);
                        },
                        child: const Text('Camera'),
                      ),
                    ],
                  ),
                ],
              ),
              Column(
                children: [
                  const Text(
                    'Pick a Video',
                  ),
                  _video == null
                      ? const Text('No media selected.')
                      : _video!.path.endsWith('.mp4')
                          ? VideoPlayerWidget(file: _video!)
                          : Image.file(_video!),
                  const SizedBox(
                    height: 10,
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      ElevatedButton(
                        onPressed: () {
                          pickVideo(ImageSource.gallery);
                        },
                        child: const Text('Gallery'),
                      ),
                      ElevatedButton(
                        onPressed: () {
                          pickVideo(ImageSource.camera);
                        },
                        child: const Text('Camera'),
                      ),
                    ],
                  ),
                ],
              )
            ],
          ),
        ),
      ),
    );
  }
}

// class VideoPlayerWidget extends StatefulWidget {
//   final File file;

//   const VideoPlayerWidget({super.key, required this.file});

//   @override
//   _VideoPlayerWidgetState createState() => _VideoPlayerWidgetState();
// }

// class _VideoPlayerWidgetState extends State<VideoPlayerWidget> {
//   late VideoPlayerController _controller;
//   bool _isInitialized = false;

//   @override
//   void initState() {
//     super.initState();
//     _controller = VideoPlayerController.file(widget.file)
//       ..initialize().then((_) {
//         setState(() {
//           _isInitialized = true;
//         });
//         _controller.play();  // Auto-play after initialization
//       });
//   }

//   @override
//   void dispose() {
//     _controller.dispose();  // Dispose the controller when the widget is disposed
//     super.dispose();
//   }

//   @override
//   Widget build(BuildContext context) {
//     return _isInitialized
//         ? AspectRatio(
//             aspectRatio: _controller.value.aspectRatio,
//             child: VideoPlayer(_controller),
//           )
//         : Center(child: CircularProgressIndicator());
//   }
// }

class VideoPlayerWidget extends StatefulWidget {
  final File file;

  const VideoPlayerWidget({super.key, required this.file});

  @override
  _VideoPlayerWidgetState createState() => _VideoPlayerWidgetState();
}

class _VideoPlayerWidgetState extends State<VideoPlayerWidget> {
  late VideoPlayerController _controller;
  bool _isInitialized = false;

  @override
  void initState() {
    super.initState();
    _controller = VideoPlayerController.file(widget.file)
      ..initialize().then((_) {
        setState(() {
          _isInitialized = true;
        });
      });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return _isInitialized
        ? Stack(
            alignment: Alignment.bottomCenter,
            children: <Widget>[
              AspectRatio(
                aspectRatio: _controller.value.aspectRatio,
                child: VideoPlayer(_controller),
              ),
              _ControlsOverlay(controller: _controller),
              VideoProgressIndicator(
                _controller,
                allowScrubbing: true,
                colors: VideoProgressColors(
                  playedColor: Colors.red,
                  bufferedColor: Colors.white.withOpacity(0.5),
                  backgroundColor: Colors.grey,
                ),
              ),
            ],
          )
        : const Center(child: CircularProgressIndicator());
  }
}

class _ControlsOverlay extends StatelessWidget {
  const _ControlsOverlay({Key? key, required this.controller})
      : super(key: key);

  static const _iconSize = 48.0;
  final VideoPlayerController controller;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: <Widget>[
        if (!controller.value.isPlaying)
          Center(
            child: IconButton(
              icon: Icon(
                controller.value.isPlaying ? Icons.pause : Icons.play_arrow,
                color: Colors.white,
                size: _iconSize,
              ),
              onPressed: () {
                controller.value.isPlaying
                    ? controller.pause()
                    : controller.play();
              },
            ),
          ),
        // if (controller.value.isPlaying)
        //   Center(
        //     child: IconButton(
        //       icon: Icon(
        //         Icons.pause,
        //         color: Colors.white,
        //         size: _iconSize,
        //       ),
        //       onPressed: () {
        //         controller.pause();
        //       },
        //     ),
        //   ),
        Positioned(
          bottom: 10.0,
          left: 10.0,
          right: 10.0,
          child: Row(
            children: <Widget>[
              IconButton(
                icon: const Icon(
                  Icons.replay_10,
                  color: Colors.white,
                ),
                onPressed: () {
                  final newPosition =
                      controller.value.position - const Duration(seconds: 10);
                  controller.seekTo(newPosition >= Duration.zero
                      ? newPosition
                      : Duration.zero);
                },
              ),
              const Spacer(),
              IconButton(
                icon: const Icon(
                  Icons.forward_10,
                  color: Colors.white,
                ),
                onPressed: () {
                  final maxPosition = controller.value.duration;
                  final newPosition =
                      controller.value.position + const Duration(seconds: 10);
                  controller.seekTo(
                      newPosition <= maxPosition ? newPosition : maxPosition);
                },
              ),
            ],
          ),
        ),
      ],
    );
  }
}
