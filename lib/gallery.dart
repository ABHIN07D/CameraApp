import 'dart:io';

import 'package:cemara/homescreen.dart';
import 'package:cemara/imagefullscreen.dart';
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';

class Gallery extends StatefulWidget {
  const Gallery({super.key});

  @override
  State<Gallery> createState() => _GalleryState();
}

class _GalleryState extends State<Gallery> {
  List<File> _images = [];
  @override
  void initState() {
    super.initState();
    _loadImage();
  }

  Future<void> _loadImage() async {
    final Directory appDir = await getApplicationDocumentsDirectory();
    final Directory imgDir = Directory("${appDir.path}/Capturedimage");

    if (await imgDir.exists()) {
      final List<File> imageFiles = [];

      await for (final file in imgDir.list()) {
        if (file.path.endsWith('.jpg') || file.path.endsWith('.png')) {
          imageFiles.add(File(file.path));
        }
      }

      setState(() {
        _images = imageFiles;
      });
    }
  }

  void sortLatest() {
    setState(() {
      _images.sort(
        (a, b) => b.lastModifiedSync().compareTo(a.lastModifiedSync()),
      );
    });
  }

  void sortold() {
    _images.sort(
      (a, b) => a.lastModifiedSync().compareTo(b.lastModifiedSync()),
    );
  }

  void sortAsc() {
    setState(() {
      _images.sort((a, b) => a.path.compareTo(b.path));
    });
  }

  void sortDsc() {
    setState(() {
      _images.sort((a, b) => b.path.compareTo(a.path));
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => HomeScreen()),
            );
          },
          icon: Icon(Icons.arrow_back),
        ),
        centerTitle: true,
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
        title: Text(
          "Gallery",
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
        ),
        actions: [
          PopupMenuButton<String>(
            onSelected: (value) {
              switch (value) {
                case 'Latest':
                  sortLatest();
                  ScaffoldMessenger.of(
                    context,
                  ).showSnackBar(SnackBar(content: Text('Sort by Latest')));
                  break;
                case 'Oldest':
                  sortold();
                   ScaffoldMessenger.of(
                    context,
                  ).showSnackBar(SnackBar(content: Text('Sort by Oldest')));
                  break;
                case 'Name_Asc':
                  sortAsc();
                   ScaffoldMessenger.of(
                    context,
                  ).showSnackBar(SnackBar(content: Text('Sort by A-Z')));
                  break;
                case "Name_Dsc":
                  sortDsc();
                   ScaffoldMessenger.of(
                    context,
                  ).showSnackBar(SnackBar(content: Text('Sort by Z-A')));
                  break;
              }
            },
            tooltip: 'Sort by',
            itemBuilder: (context) => [
              PopupMenuItem( value: 'Latest', child: Text("Latest")),
              PopupMenuItem(value: 'Oldest', child: Text('Oldest')),
              PopupMenuItem(value:'Name_Asc' , child: Text('Name A-Z')),
              PopupMenuItem( value:"Name_Dsc" , child: Text('Name Z-A')),
            ],
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _loadImage,
        color: Colors.blue,
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Expanded(
                child: GridView.builder(
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 3,
                    mainAxisSpacing: 10,
                    crossAxisSpacing: 10,
                    childAspectRatio: 1,
                  ),
                  itemCount: _images.length,
                  itemBuilder: (context, index) {
                    return GestureDetector(
                      onTap: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (context) =>
                                FullScreen(imageFile: _images[index]),
                          ),
                        );
                      },
                      child: Container(
                        decoration: BoxDecoration(
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black38,
                              blurRadius: 4,
                              offset: Offset(2, 2),
                            ),
                          ],
                        ),
                        child: Image.file(_images[index], fit: BoxFit.cover),
                      ),
                    );
                  },
                ),
              ),
              Padding(
                padding: EdgeInsets.all(8),
                child: Text(
                  "Images saved in /Capturedimages folder",
                  style: TextStyle(fontSize: 12, fontStyle: FontStyle.italic),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
