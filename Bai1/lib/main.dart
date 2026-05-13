import 'package:flutter/material.dart';
import 'sms_reader_app.dart';
import 'contacts_list_screen.dart';
import 'sms_analyzer_screen.dart';

void main() {
  runApp(const MainApp());
}

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Tuan9',
      theme: ThemeData(
        primarySwatch: Colors.blue,
        useMaterial3: true,
      ),
      home: const MainHomePage(),
    );
  }
}

class MainHomePage extends StatelessWidget {
  const MainHomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        title: const Text(
            'Tuan9',
            style: TextStyle(fontWeight: FontWeight.bold)
        ),
        centerTitle: true,
        backgroundColor: Colors.white,
        elevation: 0,
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center, // Canh giữa theo chiều dọc
            crossAxisAlignment: CrossAxisAlignment.stretch, // Kéo giãn nút đều 2 bên
            children: [
              const Text(
                'Welcome, Thèn Scu!',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: Colors.redAccent,
                ),
              ),
              const SizedBox(height: 40),

              // --- Nút 1: SMS Reader ---
              _buildMenuButton(
                context,
                title: 'Đọc Tin Nhắn (SMS)',
                icon: Icons.message,
                color: Colors.blueAccent,
                targetPage: const SmsReaderHome(),
              ),
              const SizedBox(height: 16),

              // --- Nút 2: Quản lý danh bạ ---
              _buildMenuButton(
                context,
                title: 'Quản Lý Danh Bạ',
                icon: Icons.contacts,
                color: Colors.green,
                targetPage: const ContactsListScreen(),
              ),
              const SizedBox(height: 16),

              // --- Nút 3: SMS Analyzer ---
              _buildMenuButton(
                context,
                title: 'Bài 5: SMS Analyzer',
                icon: Icons.analytics,
                color: Colors.purple,
                targetPage: const SmsAnalyzerScreen(),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Hàm custom tạo nút bấm
  Widget _buildMenuButton(BuildContext context, {
    required String title,
    required IconData icon,
    required Color color,
    required Widget targetPage
  }) {
    return ElevatedButton.icon(
      onPressed: () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => targetPage),
        );
      },
      icon: Icon(icon, color: Colors.white),
      label: Text(
        title,
        style: const TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.bold,
          color: Colors.white,
        ),
      ),
      style: ElevatedButton.styleFrom(
        backgroundColor: color,
        padding: const EdgeInsets.symmetric(vertical: 18),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12), // Bo góc
        ),
        elevation: 3, // Tạo bóng đổ nhẹ
      ),
    );
  }
}