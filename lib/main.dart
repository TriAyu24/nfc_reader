import 'package:flutter/material.dart';
import 'package:nfc_manager/nfc_manager.dart';
import 'package:intl/intl.dart';

void main() {
  runApp(const MainApp());
}

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
         debugShowCheckedModeBanner: false,
      home: NFCReaderScreen(),
    );
  }
}

class NFCReaderScreen extends StatefulWidget {
  const NFCReaderScreen({super.key});
  
  @override
  State<StatefulWidget> createState() => _NFCReaderScreenState();
  }
  
  class _NFCReaderScreenState extends State<NFCReaderScreen> {
  final List<String> _nfcIds = [];       // Daftar history NFC yang terbaca
  bool _isScanning = true;              // Status apakah sedang scanning
  double _progressValue = 0.0;           // Progress bar (0.0 - 1.0)
  Color _statusColor = Colors.blue;      // Warna indikator status
  String _statusText = "Tekan tombol untuk memulai pemindaian";
  
  @override
  void initState() {
    super.initState();
    _checkNFCAvailability();
  }

  void _checkNFCAvailability() async {
  bool isAvailable = await NfcManager.instance.isAvailable();
  if (!isAvailable) {
    setState(() {
      _nfcIds.add("NFC tidak tersedia pada perangkat ini");
    });
  }

    void _startNFCScan() {
    if (_isScanning) return;  // Cegah double scanning
    setState(() {
      _isScanning = true;
      _progressValue = 0.2;
      _statusColor = Colors.orange;
      _statusText = "Scanning NFC...";
    });
  }

    NfcManager.instance.startSession(
      onDiscovered: (NfcTag tag) async {
        var nfcData = tag.data;
        String? nfcId = nfcData['nfca']?['identifier']?.toString();
        String timeStamp = DateFormat('yyyy-MM-dd HH:mm:ss').format(DateTime.now());

        if (nfcId != null) {
          setState(() {
            _nfcIds.insert(0, "$timeStamp - NFC ID: $nfcId");
            _progressValue = 1.0;
            _statusColor = Colors.green;
            _statusText = "Kartu berhasil dibaca!";
          });
        } else {
          setState(() {
            _nfcIds.insert(0, "$timeStamp - Tidak dapat membaca ID NFC");
            _progressValue = 1.0;
            _statusColor = Colors.red;
            _statusText = "Gagal membaca kartu";
          });
        }
      },
    );
  }
  void _stopNFCScan() async {
    await NfcManager.instance.stopSession();
    setState(() {
      _isScanning = false;
      _progressValue = 0.0;
      _statusColor = Colors.blue;
      _statusText = "Tekan tombol untuk memulai pemindaian";
    });
  }
  
  @override
  Widget build(BuildContext context) {
    return Scaffold (
      appBar: AppBar(
        title: const Text("NFC Reader"),
      ),
      body: Padding(
        padding: EdgeInsets.all(16.0),
        child: Column(
          children: [
            // Status
            Container(
              padding: EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: _statusColor,
                borderRadius: BorderRadius.circular(10)
              ),
              child: Text(
                _statusText,
                style: TextStyle(color: Colors.amber, fontSize: 18)),
            ),
            AnimatedContainer(
              duration: Duration(seconds: 1),
              width: 100,
              height: 100,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: _isScanning ? Colors.orange : Colors.grey,
              ),
              child: Icon(Icons.nfc, size: 50, color: Colors.white),
            )
            // Indikator scanning
            // Progress bar
            // List nfc yang berhasil dibaca
            // Tombol scan dan stop scanning
          ],
        ),
      ),
    );
  }
}