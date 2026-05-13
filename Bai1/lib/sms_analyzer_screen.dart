import 'package:flutter/material.dart';
import 'package:another_telephony/telephony.dart';
import 'package:permission_handler/permission_handler.dart';

class SmsAnalyzerScreen extends StatefulWidget {
  const SmsAnalyzerScreen({super.key});

  @override
  State<SmsAnalyzerScreen> createState() => _SmsAnalyzerScreenState();
}

class _SmsAnalyzerScreenState extends State<SmsAnalyzerScreen> {
  final Telephony telephony = Telephony.instance;
  List<SmsMessage> _messages = [];
  bool _isLoading = true;
  String _searchPhone = "";

  @override
  void initState() {
    super.initState();
    _loadMessages();
  }

  Future<void> _loadMessages() async {
    var status = await Permission.sms.request();
    if (status.isGranted) {
      List<SmsMessage> messages = await telephony.getInboxSms();
      setState(() {
        _messages = messages;
        _isLoading = false;
      });
    } else {
      setState(() => _isLoading = false);
    }
  }

  // Hàm móc mã OTP
  void _showOTP(String text) {
    RegExp regExp = RegExp(r'\d{6}'); // Tìm đại 6 số liền nhau
    var match = regExp.firstMatch(text);
    String otp = match != null ? match.group(0)! : "Không có 6 số nào ở đây cả!";

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Mã OTP bắt được:"),
        content: Text(otp, style: const TextStyle(fontSize: 24)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    // Lọc danh sách
    List<SmsMessage> qcList = _messages.where((m) => m.body != null && m.body!.startsWith('[QC]')).toList();
    List<SmsMessage> otpList = _messages.where((m) => m.body != null && m.body!.contains('[OTP]')).toList();
    List<SmsMessage> searchList = _messages.where((m) => m.address != null && m.address!.contains(_searchPhone)).toList();

    // Tính thống kê tháng [cite: 756]
    Map<String, int> monthStats = {};
    for (var m in _messages) {
      if (m.date != null) {
        DateTime d = DateTime.fromMillisecondsSinceEpoch(m.date!);
        String thang = "${d.month}/${d.year}";
        monthStats[thang] = (monthStats[thang] ?? 0) + 1;
      }
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Bài 5: Phân Tích SMS')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Phần 1: Thống kê
            const Text('1. THỐNG KÊ CHUNG', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.blue)),
            Text('Tổng số tin nhắn trong máy: ${_messages.length}', style: const TextStyle(fontSize: 16)),
            const SizedBox(height: 8),
            const Text('Theo tháng/năm:'),
            ...monthStats.entries.map((e) => Text('- Tháng ${e.key}: ${e.value} tin nhắn')).toList(),
            const Divider(thickness: 2),

            // Phần 2: Lọc SĐT
            const Text('2. TÌM THEO SỐ ĐIỆN THOẠI', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.blue)),
            TextField(
              onChanged: (val) => setState(() => _searchPhone = val),
              decoration: const InputDecoration(hintText: 'Gõ số điện thoại vào đây...'),
            ),
            if (_searchPhone.isNotEmpty)
              ...searchList.map((m) => ListTile(
                title: Text(m.address ?? ''),
                subtitle: Text(m.body ?? ''),
                tileColor: Colors.grey[200],
              )).toList(),
            const Divider(thickness: 2),

            // Phần 3: Tin nhắn Quảng cáo
            const Text('3. LỌC TIN NHẮN [QC]', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.blue)),
            if (qcList.isEmpty) const Text('Không có tin nhắn quảng cáo nào.'),
            ...qcList.map((m) => ListTile(
                title: Text(m.address ?? ''),
                subtitle: Text(m.body ?? '')
            )).toList(),
            const Divider(thickness: 2),

            // Phần 4: Tin nhắn OTP
            const Text('4. LỌC TIN NHẮN [OTP]', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.blue)),
            const Text('(Bấm vào tin nhắn để xem mã 6 số)', style: TextStyle(fontStyle: FontStyle.italic)),
            if (otpList.isEmpty) const Text('Không có tin nhắn OTP nào.'),
            ...otpList.map((m) => ListTile(
              title: Text(m.address ?? ''),
              subtitle: Text(m.body ?? ''),
              tileColor: Colors.yellow[100],
              onTap: () => _showOTP(m.body ?? ''), // Click vào chạy hàm show OTP
            )).toList(),
          ],
        ),
      ),
    );
  }
}