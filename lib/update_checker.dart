import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:dio/dio.dart';
import 'package:flutter_downloader/flutter_downloader.dart';
import 'package:install_plugin/install_plugin.dart';

class UpdateChecker extends StatefulWidget {
  @override
  _UpdateCheckerState createState() => _UpdateCheckerState();
}

class _UpdateCheckerState extends State<UpdateChecker> {
  String _currentVersion = '';
  String _latestVersion = '';
  String _apkUrl = '';

  @override
  void initState() {
    super.initState();
    FlutterDownloader.initialize(debug: true);
    _checkForUpdates();
  }

  Future<void> _checkForUpdates() async {
    PackageInfo packageInfo = await PackageInfo.fromPlatform();
    setState(() => _currentVersion = packageInfo.version);

    try {
      Response response = await Dio().get(
        'https://raw.githubusercontent.com/sFrostUniverse/FrostHub/master/apk/frosthub_update.json',
      ); // replace with your JSON link
      Map<String, dynamic> data = json.decode(response.data);
      setState(() {
        _latestVersion = data['version'];
        _apkUrl = data['apk_url'];
      });

      if (_currentVersion != _latestVersion) {
        _showUpdateDialog();
      }
    } catch (e) {
      print("Error checking update: $e");
    }
  }

  void _showUpdateDialog() {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text('Update Available'),
        content: Text('A new version ($_latestVersion) is available.'),
        actions: [
          TextButton(
            onPressed: () async {
              Navigator.pop(context);
              await _downloadAndInstall();
            },
            child: Text('Update'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Later'),
          ),
        ],
      ),
    );
  }

  Future<void> _downloadAndInstall() async {
    final taskId = await FlutterDownloader.enqueue(
      url: _apkUrl,
      savedDir: '/storage/emulated/0/Download',
      fileName: 'FrostHub.apk',
      showNotification: true,
      openFileFromNotification: true,
    );

    FlutterDownloader.registerCallback((id, status, progress) {
      if (id == taskId && status == DownloadTaskStatus.complete) {
        InstallPlugin.installApk('/storage/emulated/0/Download/FrostHub.apk');
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('FrostHub Update Test')),
      body: Center(
        child: Text(
          'Current Version: $_currentVersion\nLatest Version: $_latestVersion',
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 18),
        ),
      ),
    );
  }
}
