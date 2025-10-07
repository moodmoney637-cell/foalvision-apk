import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import '../services/security_service.dart';

class ReportScreen extends StatefulWidget {
  final String reportPath;
  ReportScreen({required this.reportPath});
  @override
  _ReportScreenState createState() => _ReportScreenState();
}

class _ReportScreenState extends State<ReportScreen> {
  final SecurityService _security = SecurityService();
  String _password = '';
  Map<String, dynamic>? _report;

  Future _loadReport() async {
    if (_password.length < 4) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Enter master password to decrypt')));
      return;
    }
    final decrypted = await _security.loadAndDecryptReport(widget.reportPath, _password);
    setState(() => _report = decrypted);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Report')),
      body: Padding(
        padding: EdgeInsets.all(16),
        child: Column(children: [
          TextField(obscureText: true, decoration: InputDecoration(labelText: 'Master Password'), onChanged: (v) => _password = v),
          SizedBox(height: 12),
          ElevatedButton(onPressed: _loadReport, child: Text('Decrypt & View Report')),
          SizedBox(height: 12),
          if (_report != null) Expanded(child: SingleChildScrollView(child: Text(JsonEncoder.withIndent('  ').convert(_report)))),
        ]),
      ),
    );
  }
}