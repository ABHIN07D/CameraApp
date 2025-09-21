import 'dart:io';

import 'package:cemara/gallery.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final ImagePicker _picker=ImagePicker();

  Future<void>openCam()async{
    final status=await Permission.camera.request();
    if(status.isGranted){
      final XFile? photo= await _picker.pickImage(source: ImageSource.camera);
      if(photo!=null){
        final Directory dir=await _costumDir();
        final String newepath= p.join(dir.path,'IMG_${DateTime.now().millisecondsSinceEpoch}.jpg');

        await File(photo.path).copy(newepath);

        if(mounted){
          Navigator.push(context,MaterialPageRoute(builder: (context)=>Gallery()));
          
        }else{
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text("Permission Denied")));
        }
      }
    }
  }
  Future<Directory>_costumDir()async{
    final Directory appDir= await getApplicationDocumentsDirectory();
    final Directory costumDir= Directory("${appDir.path}/Capturedimage");
    if(!await costumDir.exists()){
      await costumDir.create(recursive: true);
    }
    return costumDir;
  }
  @override
  Widget build(BuildContext context) {
    return Scaffold(
        appBar: AppBar(
          automaticallyImplyLeading: false,
          centerTitle:true,
          backgroundColor: Colors.blue,
          foregroundColor: Colors.white,
          title: Text("Photo Capture App",style: TextStyle(fontSize: 20,fontWeight: FontWeight.bold),),
        ),
        body: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Center(
              child: ElevatedButton.icon(onPressed: (){
                openCam();
              },
              icon:Icon(Icons.camera,color: Colors.blue,),
              label:Text("Open Camera",style: TextStyle(fontSize: 15,fontWeight: FontWeight.bold,color: Colors.blue),))
            ),
            SizedBox(height: 10),
             Center(
              child: ElevatedButton.icon(onPressed: (){
                Navigator.of(context).push(MaterialPageRoute(builder:(context)=>Gallery()));
              },
              icon:Icon(Icons.photo,color: Colors.blue,),
              label:Text("Open Gallery",style: TextStyle(fontSize: 15,fontWeight: FontWeight.bold,color: Colors.blue),))
            ),
          ],

        ),
    );
  }
}