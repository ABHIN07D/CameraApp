import 'dart:io';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:share_plus/share_plus.dart';
import 'package:cemara/gallery.dart';

class FullScreen extends StatefulWidget {
  final File imageFile;

  const FullScreen({super.key, required this.imageFile});

  @override
  State<FullScreen> createState() => _FullScreenState();
}

class _FullScreenState extends State<FullScreen> {
  String title = '';
  String subTitle = '';

  @override
  void initState() {
    super.initState();
    dateAndtime();
  }

  Future<void> dateAndtime() async {
    DateTime lastmodified = await widget.imageFile.lastModified();
    String date = DateFormat.yMMMMd().format(lastmodified);
    String time = DateFormat.jm().format(lastmodified);

    setState(() {
      title = date;
      subTitle = time;
    });
  }

  Future<void> delete() async {
    if (await widget.imageFile.exists()) {
      await widget.imageFile.delete();
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => Gallery()),
      );
    }
  }

  Widget _buildShareIcon(IconData icon, String label, VoidCallback onTap) {
    return GestureDetector(
      onTap: () {
        Navigator.pop(context);
        onTap();
      },
      child: Column(
        children: [
          CircleAvatar(
            radius: 28,
            backgroundColor: Colors.white,
            child: Icon(icon, size: 30, color: Colors.blue),
          ),
          const SizedBox(height: 8),
          Text(label, style: TextStyle(fontSize: 12, color: Colors.white)),
        ],
      ),
    );
  }

  void _showShareOptions() {
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF2D2D2D),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(25)),
      ),
      builder: (context) {
        return Container(
          height: 250,
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "Share via",
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _buildShareIcon(Icons.message, 'WhatsApp', () {
                    Share.shareXFiles([
                      XFile(widget.imageFile.path),
                    ], text: 'Sahred From my photo app');
                  }),
                  _buildShareIcon(Icons.facebook, 'Facebook', () {
                    Share.shareXFiles([
                      XFile(widget.imageFile.path),
                    ], text: 'Sharing to Facebook');
                  }),
                  _buildShareIcon(Icons.bluetooth, 'Bluetooth', () {
                    Share.shareXFiles([
                      XFile(widget.imageFile.path),
                    ], text: 'Sharing via Bluetooth');
                  }),
                  _buildShareIcon(Icons.more_horiz, 'More', () {
                    Share.shareXFiles([
                      XFile(widget.imageFile.path),
                    ], text: 'Shared from my photo app!');
                  }),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        foregroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back),
          onPressed: () => Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (context) => Gallery()),
          ),
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            SizedBox(height: 4),
            Text(
              subTitle,
              style: TextStyle(fontSize: 11, color: Colors.grey[500]),
            ),
          ],
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: Center(
              child: Image.file(widget.imageFile, fit: BoxFit.contain),
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(bottom: 40.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                IconButton(
                  icon: Icon(Icons.delete, color: Colors.white70),
                  onPressed: () {
                    showDialog(
                      context: context,
                      builder: (ctx) => AlertDialog(
                        title: Text("Delete Image"),
                        content: Text(
                          "Are you sure you want to delete this image?",
                        ),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.pop(ctx),
                            child: Text(
                              "Cancel",
                              style: TextStyle(color: Colors.blue),
                            ),
                          ),
                          TextButton(
                            onPressed: () {
                              Navigator.pop(ctx);
                              delete();
                            },
                            child: Text(
                              "Delete",
                              style: TextStyle(color: Colors.red),
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
                IconButton(
                  onPressed: () async {
                    final file = widget.imageFile;

                    final bytes = await file.length();
                    final sizeInMB = (bytes / (1024*1024)).toStringAsFixed(2);

                    final modified = await file.lastModified();
                    final date = DateFormat.yMMMMd().format(modified);
                    final time = DateFormat.jm().format(modified);

                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          "$date at $time\n Path: ${file.path}\n Size: $sizeInMB MB",
                          style: TextStyle(fontSize: 13),
                        ),
                        duration: Duration(seconds: 5),
                      ),
                    );
                  },
                  icon: Icon(Icons.info),
                  color: Colors.white,
                ),

                IconButton(
                  icon: Icon(Icons.share, color: Colors.white70),
                  onPressed: _showShareOptions,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
