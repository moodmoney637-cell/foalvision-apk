import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../services/model_service.dart';
import '../services/security_service.dart';
import 'report_screen.dart';

class AnalyzeScreen extends StatefulWidget {
  @override
  _AnalyzeScreenState createState() => _AnalyzeScreenState();
}

class _AnalyzeScreenState extends State<AnalyzeScreen> {
  File? _imageFile;
  File? _videoFile;
  File? _audioFile;
  final picker = ImagePicker();
  final ModelService _modelService = ModelService();
  final SecurityService _security = SecurityService();
  String _password = '';
  bool _busy = false;

  Future pickImage() async {
    final picked = await picker.pickImage(source: ImageSource.camera);
    if (picked != null) setState(() => _imageFile = File(picked.path));
  }

  Future pickVideo() async {
    final picked = await picker.pickVideo(source: ImageSource.camera);
    if (picked != null) setState(() => _videoFile = File(picked.path));
  }

  Future analyze() async {
    if (_imageFile == null && _videoFile == null && _audioFile == null) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Please capture or choose at least one file')));
      return;
    }
    if (_password.length < 4) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Set a master password (min 4 chars)')));
      return;
    }

    setState(() => _busy = true);
    await _modelService.loadModels();
    final features = await _modelService.analyzeFiles(image: _imageFile, video: _videoFile, audio: _audioFile);

    final reportId = DateTime.now().millisecondsSinceEpoch.toString();
    final report = {
      'foal_id': 'FWAI-$reportId',
      'timestamp': DateTime.now().toIso8601String(),
      'features': features,
    };

    final encryptedPath = await _security.encryptAndSaveReport(report, _password);

    setState(() => _busy = false);
    Navigator.push(context, MaterialPageRoute(builder: (_) => ReportScreen(reportPath: encryptedPath)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Analyze Foal')),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(16),
        child: Column(children: [
          TextField(decoration: InputDecoration(labelText: 'Master Password'), obscureText: true, onChanged: (v) => _password = v),
          SizedBox(height: 12),
          Row(children: [
            ElevatedButton(onPressed: pickImage, child: Text('Capture Photo')),
            SizedBox(width: 8),
            ElevatedButton(onPressed: pickVideo, child: Text('Capture Video')),
          ]),
          SizedBox(height: 12),
          if (_imageFile != null) Image.file(_imageFile!, height: 180),
          if (_videoFile != null) Text('Video selected: ' + _videoFile!.path.split('/').last),
          SizedBox(height: 18),
          _busy ? CircularProgressIndicator() : ElevatedButton(onPressed: analyze, child: Text('Run Analysis')),
        ]),
      ),
    );
  }
}