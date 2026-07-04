import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart'; // Menggunakan url_launcher modern untuk kirim SMS

// Fungsi entry point cadangan khusus untuk keperluan debugging halaman ini saja
void main() {
  runApp(const MyAppSMS());
}

class MyAppSMS extends StatelessWidget {
  const MyAppSMS({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Praktikum Kirim SMS',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Color(0xFF5FA0EB)),
        useMaterial3: true, // Mengaktifkan standarisasi UI Material 3
      ),
      home: const SmsPage(title: 'Demo Kirim SMS'),
    );
  }
}

class SmsPage extends StatefulWidget {
  const SmsPage({Key? key, required this.title}) : super(key: key);
  final String title;

  @override
  State<SmsPage> createState() => _SmsPageState();
}

class _SmsPageState extends State<SmsPage> {
  final TextEditingController _numController = TextEditingController();
  final TextEditingController _msgController = TextEditingController();

  // Fungsi kirim SMS modern menggunakan skema Uri yang valid sesuai library terbaru
  Future<void> _sendSMS(String phoneNumber, String message) async {
    // Membuat skema url sms terstruktur dengan parameter query body pesan
    final Uri smsUri = Uri(
      scheme: 'sms',
      path: phoneNumber,
      queryParameters: <String, String>{
        'body': message,
      },
    );

    if (await canLaunchUrl(smsUri)) {
      await launchUrl(smsUri);
    } else {
      // Menampilkan SnackBar jika aplikasi native SMS gagal merespons skema
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
              content: Text(
                  'Tidak dapat membuka aplikasi SMS untuk nomor: $phoneNumber')),
        );
      }
    }
  }

  @override
  void dispose() {
    _numController.dispose();
    _msgController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.title),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.start,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SizedBox(height: 10),
            TextField(
              controller: _numController,
              keyboardType: TextInputType.phone,
              decoration: const InputDecoration(
                labelText: 'Nomor HP Tujuan',
              ),
            ),
            const SizedBox(height: 20.0),
            TextField(
              controller: _msgController,
              maxLines: 4,
              keyboardType: TextInputType.text,
              decoration: const InputDecoration(
                labelText: 'Test kirim SMS',
              ),
            ),
            const SizedBox(height: 30.0),
            ElevatedButton.icon(
              onPressed: () {
                if (_numController.text.isNotEmpty &&
                    _msgController.text.isNotEmpty) {
                  _sendSMS(_numController.text, _msgController.text);
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                        content: Text('Nomor dan pesan tidak boleh kosong!')),
                  );
                }
              },
              icon: const Icon(Icons.sms),
              label: const Text('Demo Kirim SMS'),
              style: ElevatedButton.styleFrom(
                padding:
                    const EdgeInsets.symmetric(horizontal: 30, vertical: 15),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
