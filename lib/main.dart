import 'dart:async';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({Key? key}) : super(key: key); // Menggunakan struktur key terbaru

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'URL Launcher Modern',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
        useMaterial3: true, // Mengaktifkan desain UI Material 3 terbaru
      ),
      home: const MyHomePage(title: 'URL Launcher Modern'),
    );
  }
}

class MyHomePage extends StatefulWidget {
  const MyHomePage({Key? key, required this.title}) : super(key: key);
  final String title;

  @override
  State<MyHomePage> createState() =>
      _MyHomePageState(); // Format penulisan state modern
}

class _MyHomePageState extends State<MyHomePage> {
  bool _hasCallSupport = false;
  Future<void>? _launched;
  String _phone = '';

  @override
  void initState() {
    super.initState();
    // Memeriksa dukungan panggilan telepon menggunakan Uri terstruktur
    canLaunchUrl(Uri(scheme: 'tel', path: '123')).then((bool result) {
      setState(() {
        _hasCallSupport = result;
      });
    });
  }

  // Fungsi melakukan panggilan telepon versi modern
  Future<void> _makePhoneCall(String phoneNumber) async {
    final Uri launchUri = Uri(
      scheme: 'tel',
      path: phoneNumber,
    );
    if (await canLaunchUrl(launchUri)) {
      await launchUrl(launchUri);
    } else {
      throw 'Tidak dapat melakukan panggilan ke $phoneNumber';
    }
  }

  // Fungsi membuka browser versi modern (wajib menggunakan launchUrl)
  Future<void> _launchInBrowser(Uri url) async {
    if (!await launchUrl(
      url,
      mode: LaunchMode
          .externalApplication, // Membuka langsung di default browser HP
    )) {
      throw 'Tidak dapat membuka halaman web: $url';
    }
  }

  Widget _launchStatus(BuildContext context, AsyncSnapshot<void> snapshot) {
    if (snapshot.hasError) {
      return Text('Error: ${snapshot.error}',
          style: const TextStyle(color: Colors.red));
    } else {
      return const Text('');
    }
  }

  @override
  Widget build(BuildContext context) {
    // Mengonversi string URL ke dalam format objek Uri yang valid
    final Uri toLaunch = Uri.parse('https://www.polbeng.ac.id/');

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.title),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16.0),
        children: [
          Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              TextField(
                onChanged: (String text) => _phone = text,
                keyboardType: TextInputType.phone,
                decoration: const InputDecoration(
                  hintText: 'Masukkan nomor telepon',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 15),
              ElevatedButton(
                onPressed: _hasCallSupport
                    ? () => setState(() {
                          _launched = _makePhoneCall(_phone);
                        })
                    : null,
                child: _hasCallSupport
                    ? const Text('Panggil Nomor Telepon')
                    : const Text('Fitur Panggilan Tidak Didukung'),
              ),
              const Divider(height: 40),
              Text(
                'Link Web: $toLaunch',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 15),
              ElevatedButton(
                onPressed: () => setState(() {
                  _launched = _launchInBrowser(toLaunch);
                }),
                child: const Text('Buka di Browser'),
              ),
              const SizedBox(height: 20),
              FutureBuilder<void>(future: _launched, builder: _launchStatus),
            ],
          ),
        ],
      ),
    );
  }
}
