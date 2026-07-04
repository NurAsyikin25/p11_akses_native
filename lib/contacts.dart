import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter_contacts/flutter_contacts.dart';
import 'package:url_launcher/url_launcher.dart';

void main() async {
  // Memastikan inisialisasi binding Flutter selesai sebelum menjalankan aplikasi
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Read Contact App',
      theme: ThemeData(
        primarySwatch: Colors.blue,
      ),
      home: const MyHomePage(),
      debugShowCheckedModeBanner:
          false, // Menghilangkan banner debug sesuai modul
    );
  }
}

class MyHomePage extends StatefulWidget {
  const MyHomePage({Key? key}) : super(key: key);

  @override
  _MyHomePageState createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  List<Contact>? contacts;

  @override
  void initState() {
    super.initState();
    getContact();
  }

  // Fungsi membaca kontak sesuai dengan logika modul (diperbarui untuk kestabilan)
  void getContact() async {
    // Meminta izin akses kontak ke sistem OS
    if (await FlutterContacts.requestPermission()) {
      // Jika diizinkan, ambil kontak beserta properti nama, nomor, dan foto
      contacts = await FlutterContacts.getContacts(
        withProperties: true,
        withPhoto: true,
      );
      setState(() {});
    }
  }

  // Fungsi melakukan panggilan telepon (Menggunakan launchUrl standar terbaru)
  Future<void> _makeCall(String phoneNumber) async {
    final Uri launchUri = Uri(
      scheme: 'tel',
      path: phoneNumber,
    );
    if (await canLaunchUrl(launchUri)) {
      await launchUrl(launchUri);
    } else {
      print('Tidak dapat melakukan panggilan ke $phoneNumber');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          "Read Contact App",
          style: TextStyle(color: Colors.blue),
        ),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      // Jika data kontak masih null (proses loading), tampilkan CircularProgressIndicator
      body: (contacts) == null
          ? const Center(child: CircularProgressIndicator())
          : ListView.builder(
              itemCount: contacts!.length,
              itemBuilder: (BuildContext context, int index) {
                Uint8List? image = contacts![index].photo;

                // Mengambil nomor telepon pertama jika ada, jika tidak ada diberi tanda "-"
                String num = (contacts![index].phones.isNotEmpty)
                    ? (contacts![index].phones.first.number)
                    : "-";

                return ListTile(
                  // Bagian Foto/Avatar lingkaran di sebelah kiri
                  leading: (contacts![index].photo == null)
                      ? const CircleAvatar(child: Icon(Icons.person))
                      : CircleAvatar(backgroundImage: MemoryImage(image!)),
                  // Bagian Nama Kontak
                  title: Text(
                      "${contacts![index].name.first} ${contacts![index].name.last}"),
                  // Bagian Nomor Handphone
                  subtitle: Text(num),
                  // Aksi ketika salah satu item kontak diketuk
                  onTap: () {
                    if (contacts![index].phones.isNotEmpty) {
                      _makeCall(num);
                    }
                  },
                );
              },
            ),
    );
  }
}
