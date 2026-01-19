import 'dart:convert';
import 'package:flutter/material.dart';
import 'dart:io' show Directory, File;
import 'package:path_provider/path_provider.dart';
import 'package:http/http.dart' as http;
import '../get flatform.dart';
import 'Media widget.dart';
import 'back_button_widget.dart';

class ImageViewWidget extends StatefulWidget {
  MediaModel data;
  bool isZoom;
  bool isHeroMode;
  String fileName;
  String path;
  bool isBackgroundChangable;
  bool isCenter;

  ImageViewWidget(
      {super.key,
        required this.data,
        this.isBackgroundChangable = false,
        this.isCenter = true,
        this.isHeroMode = false,
        this.fileName = "",
        this.path = "",
        this.isZoom = false});

  @override
  State<ImageViewWidget> createState() => _ImageViewWidgetState();
}

class _ImageViewWidgetState extends State<ImageViewWidget> {
  String filePath = "";
  bool _isLoading = true;
  Color backgroundColor = Colors.transparent;

  @override
  void initState() {
    super.initState();
    if (getPlatform() != "Web" && widget.data.url != null && widget.data.url!.isNotEmpty) {
      _loadImage();
    }
  }

  // @override
  // void didUpdateWidget(covariant ImageShowAndDownload oldWidget) {
  //   super.didUpdateWidget(oldWidget);
  //   if (widget.data.url != oldWidget.data.url) {
  //     setState(() {
  //       _isLoading = true;
  //     });
  //     _loadImage(); // Reload image when the URL changes
  //   }
  // }

  void _loadImage() async {
    final Directory appDir = widget.path.isEmpty
        ? await getApplicationDocumentsDirectory()
        : Directory(widget.path);
    String fileName = widget.data.url!.split("/").last;
    if (widget.data.url!.startsWith('https://drive.google.com')) {
      fileName = widget.data.url!.split('/d/')[1].split('/')[0];
    }
    if (widget.fileName.isNotEmpty) {
      fileName = widget.fileName.replaceAll("_", "");
    }
    filePath = '${appDir.path}/$fileName';

    if (File(filePath).existsSync()) {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    } else {
      await _download(widget.data.url!);
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _download(String fileUrl) async {
    try {
      var response;
      if (fileUrl.startsWith('https://drive.google.com')) {
        String name = fileUrl.split('/d/')[1].split('/')[0];
        fileUrl = "https://drive.google.com/uc?export=download&id=$name";
        response = await http.get(Uri.parse(fileUrl));
      } else {
        try {
          response = await http.get(Uri.parse(fileUrl));
        } catch (e) {
          fileUrl = await getFileUrl(fileUrl);
          response = await http.get(Uri.parse(fileUrl));
        }
      }
      if (response.statusCode == 200) {
        final documentDirectory = await getApplicationDocumentsDirectory();
        final newDirectory = Directory('${documentDirectory.path}');
        if (!await newDirectory.exists()) {
          await newDirectory.create(recursive: true);
        }
        final file = File(filePath);
        await file.writeAsBytes(response.bodyBytes);
      } else {
        print('Failed to download file. HTTP Status: ${response.statusCode}');
      }
    } catch (e) {
      print('Error downloading file: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    if (widget.data.url == null) {
      return Container(
        height: double.infinity,
        width: double.infinity,
        alignment: Alignment.center,
        child: Icon(Icons.error_outline),
      );
    }final isWeb = getPlatform() == "Web";

    //   // Handle Google Drive links for Web
    //   if (isWeb) {
    //     if(widget.data.url!.startsWith('https://drive.google.com')){
    //       String htmlContent = '''
    // <iframe src="https://drive.google.com/file/d/${widget.data.url!.split('/d/')[1].split('/')[0]}/preview" width="100%" height="100%" allow="autoplay"></iframe>
    // ''';
    //
    //         return InAppWebView(
    //           initialData: InAppWebViewInitialData(data: htmlContent),
    //           initialOptions: InAppWebViewGroupOptions(
    //             crossPlatform: InAppWebViewOptions(
    //               javaScriptEnabled: false,
    //               supportZoom: false,
    //               useShouldOverrideUrlLoading: true,
    //             ),
    //           ),
    //           onWebViewCreated: (controller) {
    //             // webViewController = controller;
    //           },
    //         );
    //
    //     }

    // if (widget.data.url!.startsWith('https://drive.google.com')) {
    //   String driveId = widget.data.url!.split('/d/')[1].split('/')[0];
    //   return FutureBuilder<String>(
    //     future: extractImageUrlFromDrive(driveId),
    //     builder: (context, snapshot) {
    //       if (snapshot.connectionState == ConnectionState.waiting) {
    //         return const Center(child: CircularProgressIndicator());
    //       } else if (snapshot.hasError || snapshot.data == "") {
    //         return const Center(child: Text("❌ Failed to load image."));
    //       } else {
    //         return Image.network(
    //           snapshot.data!,
    //           fit: BoxFit.cover,
    //           errorBuilder: (context, error, stackTrace) =>
    //           const Icon(Icons.broken_image),
    //         );
    //       }
    //     },
    //   );
    // } else {
    //   return Image.network(
    //     widget.data.url ?? '',
    //     fit: BoxFit.cover,
    //     webHtmlElementStrategy: WebHtmlElementStrategy.prefer,
    //     errorBuilder: (context, error, stackTrace) =>
    //     const Icon(Icons.broken_image),
    //   );
    // }
    // }

    return isWeb? Image.network(
      widget.data.url!,
      fit: BoxFit.cover,
      webHtmlElementStrategy: WebHtmlElementStrategy.prefer,
      loadingBuilder: (context, child, loadingProgress) {
        if (loadingProgress == null) return child;
        return const Center(
          child: CircularProgressIndicator(
            color: Colors.white,
          ),
        );
      },
      errorBuilder: (context, error, stackTrace) =>
      const Icon(Icons.broken_image),
    ):
    Container(
      width: double.maxFinite,
      child: _isLoading
          ? const Center(
        child: CircularProgressIndicator(color: Colors.black54),
      )
          : widget.data.url?.isNotEmpty == true
          ? widget.isHeroMode
          ? Hero(
        tag: "${widget.data.url}",
        child: image(),
      )
          : image()
          : const Icon(Icons.error_outline, color: Colors.blueGrey),
    );
  }

  Widget image() => Stack(
    children: [
      widget.isZoom
          ? InkWell(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => zoom(image: widget.data.url!),
            ),
          );
        },
        child: Container(
            width: double.infinity,
            color: backgroundColor,
            alignment: widget.isCenter ? Alignment.center : null,
            child: Image.file(
              File(filePath),
              fit: BoxFit.cover,
            )),
      )
          : Container(
          width: double.infinity,
          color: backgroundColor,
          alignment: widget.isCenter ? Alignment.center : null,
          child: Image.file(
            File(filePath),
            fit: BoxFit.cover,
          )),
      if (widget.isBackgroundChangable)
        Positioned(
            bottom: 5,
            right: 5,
            child: InkWell(
                onTap: () {
                  setState(() {
                    if (backgroundColor == Colors.white) {
                      backgroundColor = Colors.transparent;
                    } else {
                      backgroundColor = Colors.white;
                    }
                  });
                },
                child: Container(
                  decoration: BoxDecoration(
                      color: Colors.black,
                      borderRadius: BorderRadius.circular(10)),
                  child: Icon(Icons.cached),
                )))
    ],
  );
}
Future<String> getFileUrl(String? fileId) async {
  if (fileId == null) {
    throw Exception('File ID is null');
  }

  try {
    String token ="";
    String url = 'https://api.telegram.org/bot$token/getFile?file_id=$fileId';
    final response = await http.get(Uri.parse(url));

    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      String filePath = data['result']['file_path'];
      return 'https://api.telegram.org/file/bot$token/$filePath';
    } else {
      throw Exception('Failed to get file URL');
    }
  } catch (e) {
    print('Failed to get file URL. Retrying attempt');
    return "";
  }
}
class zoom extends StatefulWidget {
  String image;

  zoom({Key? key, required this.image}) : super(key: key);

  @override
  State<zoom> createState() => _zoomState();
}

class _zoomState extends State<zoom> {
  String filePath = "";
  bool _isLoading = true;
  Color backgroundColor = Colors.transparent;

  @override
  void initState() {
    super.initState();
    _loadImage();
  }

  void _loadImage() async {
    final Directory appDir = await getApplicationDocumentsDirectory();

    String fileName = widget.image.split("/").last;
    if (widget.image.startsWith('https://drive.google.com')) {
      fileName = widget.image.split('/d/')[1].split('/')[0];
    }
    filePath = '${appDir.path}/$fileName';

    if (await File(filePath).exists()) {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    } else {
      await _download(widget.image);
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _download(String fileUrl) async {
    try {
      var response;
      if (fileUrl.startsWith('https://drive.google.com')) {
        String name = fileUrl.split('/d/')[1].split('/')[0];
        fileUrl = "https://drive.google.com/uc?export=download&id=$name";
        response = await http.get(Uri.parse(fileUrl));
      } else {
        try {
          response = await http.get(Uri.parse(fileUrl));
        } catch (e) {
          fileUrl = await getFileUrl(fileUrl);
          response = await http.get(Uri.parse(fileUrl));
        }
      }
      if (response.statusCode == 200) {
        final documentDirectory = await getApplicationDocumentsDirectory();
        final newDirectory = Directory('${documentDirectory.path}');
        if (!await newDirectory.exists()) {
          await newDirectory.create(recursive: true);
        }
        final file = File(filePath);
        await file.writeAsBytes(response.bodyBytes);
      } else {
        print('Failed to download file. HTTP Status: ${response.statusCode}');
      }
    } catch (e) {
      print('Error downloading file: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            backButton(
              text: "back",
            ),
            Expanded(
              child: InteractiveViewer(
                child: Center(
                  child: _isLoading
                      ? CircularProgressIndicator()
                      : Image.file(
                    File(filePath),
                    fit: BoxFit.contain,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}