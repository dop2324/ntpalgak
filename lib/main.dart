import 'dart:io';
import 'dart:async';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:flutter/material.dart';
import 'package:note/screens/home/home.dart';
import 'package:note/screens/login/login.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

// ============================================================
// 핫픽스 버전 — 흰화면 무한 로딩 문제 해결
// 변경점:
// 1. device_info 조회에 5초 타임아웃
// 2. secure_storage 조회에 5초 타임아웃
// 3. 모든 단계 try-catch로 감싸서 실패 시에도 LoginScreen으로 진행
// 4. mounted 체크
// 5. AndroidOptions(resetOnError: true) - 키스토어 손상 자동 복구
// ============================================================

void main() {
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'membernote',
      theme: ThemeData(),
      home: MainScreen(),
    );
  }
}

class MainScreen extends StatefulWidget {
  const MainScreen({Key? key}) : super(key: key);

  @override
  _MainScreenState createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  late String _deviceIdentifier = '';

  @override
  void initState() {
    super.initState();
    _getDeviceIdentifier();
  }

  Future<void> _getDeviceIdentifier() async {
    String deviceIdentifier = '';

    // ✅ 핵심 수정 1: device_info 조회에 타임아웃 + 예외처리
    try {
      DeviceInfoPlugin deviceInfo = DeviceInfoPlugin();
      if (Platform.isAndroid) {
        AndroidDeviceInfo androidInfo = await deviceInfo.androidInfo
            .timeout(const Duration(seconds: 5));
        print(androidInfo.toMap());
        deviceIdentifier = "${androidInfo.id}";
        print(androidInfo.id);
      }
    } catch (e) {
      print('⚠️ device_info error: $e');
      // 실패해도 빈 문자열로 계속 진행
    }

    if (!mounted) return;
    setState(() {
      _deviceIdentifier = deviceIdentifier;
    });

    // API 호출
    _sendIdentifierToApi(deviceIdentifier);
  }

  Future<void> _sendIdentifierToApi(String deviceIdentifier) async {
    String? userMobile;
    String? already;

    // ✅ 핵심 수정 2: secure_storage 조회에 타임아웃 + 옵션 + 예외처리
    try {
      const storage = FlutterSecureStorage(
        aOptions: AndroidOptions(
          encryptedSharedPreferences: true,
          resetOnError: true,
        ),
      );
      userMobile = await storage
          .read(key: 'userMobile')
          .timeout(const Duration(seconds: 5));
      already = await storage
          .read(key: 'already')
          .timeout(const Duration(seconds: 5));
    } catch (e) {
      print('⚠️ secure_storage error: $e');
      // 실패 시 null 처리 → LoginScreen으로 진입
      userMobile = null;
      already = null;
    }

    print('userMobile $userMobile');
    print('already $already');

    // ✅ 핵심 수정 3: mounted 체크
    if (!mounted) return;

    if (userMobile != null && already != null) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => HomeScreen()),
      );
    } else {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => LoginScreen()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: CircularProgressIndicator(),
      ),
    );
  }
}