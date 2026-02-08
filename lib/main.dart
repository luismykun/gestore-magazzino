import 'dart:convert';
import 'package:flutter/foundation.dart'; // Per kIsWeb
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:file_picker/file_picker.dart';
import 'package:http/http.dart' as http;
import 'package:csv/csv.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    const Color primaryColor = Color(0xFFD81E27);
    const Color accentColor = Color(0xFFFFD700);

    final TextTheme appTextTheme = TextTheme(
      displayLarge:
          GoogleFonts.oswald(fontSize: 57, fontWeight: FontWeight.bold),
      titleLarge: GoogleFonts.roboto(fontSize: 22, fontWeight: FontWeight.w500),
      bodyMedium: GoogleFonts.openSans(fontSize: 14),
      headlineSmall:
          GoogleFonts.oswald(fontSize: 24, fontWeight: FontWeight.w600),
    );

    return MaterialApp(
      title: 'Gestore Magazzino',
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: primaryColor,
          primary: primaryColor,
          secondary: accentColor,
          brightness: Brightness.light,
        ),
        textTheme: appTextTheme,
        appBarTheme: AppBarTheme(
          backgroundColor: primaryColor,
          foregroundColor: Colors.white,
          titleTextStyle: GoogleFonts.oswald(
              fontSize: 24, fontWeight: FontWeight.bold, color: Colors.white),
        ),
      ),
      home: const MyHomePage(),
    );
  }
}

class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key});

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  String _statusMessage = 'Seleziona i file CSV da caricare.';
  bool _isLoading = false;

  Future<void> _processAndUploadFiles() async {
    FilePickerResult? result = await FilePicker.platform.pickFiles(
      allowMultiple: true,
      type: FileType.custom,
      allowedExtensions: ['csv'],
    );

    if (result != null && result.files.isNotEmpty) {
      setState(() {
        _isLoading = true;
        _statusMessage = 'Elaborazione dei file...';
      });

      for (var file in result.files) {
        // Controlla se il file è quello che ci aspettiamo
        if (file.name.toLowerCase().contains('it_artsortqd')) {
          await _handleArtsortqd(file);
        } else {
          // Gestisci altri file se necessario
          setState(() {
            _statusMessage = "File '${file.name}' non riconosciuto. Skippato.";
            _isLoading = false;
          });
        }
      }
    }
  }

  Future<void> _handleArtsortqd(PlatformFile file) async {
    if (file.bytes == null) return;

    try {
      // Converte i byte del file in una stringa
      final fileContent = utf8.decode(file.bytes!); 

      // Converte la stringa CSV in una lista di liste (righe)
      // Usa il punto e virgola come separatore
      final List<List<dynamic>> rowsAsListOfValues = 
          const CsvToListConverter(fieldDelimiter: ';', eol: '\n').convert(fileContent);

      if (rowsAsListOfValues.length < 2) {
        setState(() {
            _statusMessage = "Il file CSV è vuoto o contiene solo l'intestazione.";
             _isLoading = false;
        });
        return;
      }

      // Prende l'intestazione (prima riga)
      final headers = rowsAsListOfValues.first.map((e) => e.toString().trim()).toList();

      // Mappa i dati in una lista di oggetti JSON
      List<Map<String, dynamic>> jsonData = [];
      for (var i = 1; i < rowsAsListOfValues.length; i++) {
          var row = rowsAsListOfValues[i];
          // Salta le righe vuote
          if(row.where((element) => element.toString().trim().isNotEmpty).isEmpty) continue;
          
          jsonData.add({
            "MAG": row[0],
            "CODFOR": row[1],
            "DESCRIZIONE_ARTNR": row[2],
            "ARTNR": row[3],
            "DESCRIZIONE_GRM": row[4],
            "GRM": row[5],
            "STATUS": row[6],
            "SORTIM_CD": row[7],
            "PICKING": row[8],
            "COLLI_STOCK": row[9],
            "MPL_COL": row[10],
            "COL_STR": row[11],
            "COL_PAL": row[12],
          });
      }

      // Prepara la richiesta per il server
      await _sendDataToServer({'it_artsortqd': jsonData});

    } catch (e) {
      setState(() {
        _statusMessage = 'Errore durante l\'elaborazione del CSV: $e';
        _isLoading = false;
      });
    }
  }

   Future<void> _sendDataToServer(Map<String, dynamic> data) async {
    // ## MODIFICA QUI L'URL DEL TUO SERVER ##
    const String uploadUrl = 'http://localhost/php_flutter_test/backend/save_data.php';

    try {
      setState(() {
        _statusMessage = 'Invio dati al server...';
      });

      final response = await http.post(
        Uri.parse(uploadUrl),
        headers: {'Content-Type': 'application/json'},
        body: json.encode(data),
      );

      if (response.statusCode == 200) {
        final responseBody = json.decode(response.body);
        setState(() {
          _statusMessage = responseBody['message'] ?? 'Operazione completata.';
        });
      } else {
        setState(() {
          _statusMessage = 'Errore dal server: ${response.statusCode} ${response.reasonPhrase}';
        });
      }
    } catch (e) {
      setState(() {
        _statusMessage = 'Errore di connessione: $e';
      });
    } finally {
       setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Gestore Magazzino'),
      ),
      drawer: Drawer(
        child: ListView(
          padding: EdgeInsets.zero,
          children: <Widget>[
            DrawerHeader(
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.primary,
              ),
              child: Text(
                'Menu',
                style: GoogleFonts.oswald(
                  color: Colors.white,
                  fontSize: 30,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            ListTile(
              leading: const Icon(Icons.upload_file),
              title: const Text('Carica CSV'),
              onTap: () {
                Navigator.pop(context);
                _processAndUploadFiles();
              },
            ),
            ListTile(
              leading: const Icon(Icons.campaign),
              title: const Text('PROMO GA E NEGATIVI'),
              onTap: () {
                Navigator.pop(context);
                // Qui leggeremo i dati dal DB
              },
            ),
            ListTile(
              leading: const Icon(Icons.store),
              title: const Text('Segnalazioni dai PDV'),
              onTap: () {
                Navigator.pop(context);
                // Qui leggeremo i dati dal DB
              },
            ),
          ],
        ),
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (_isLoading)
                const CircularProgressIndicator()
              else
                const Icon(Icons.cloud_upload_outlined, size: 80),
              const SizedBox(height: 20),
              Text(
                _statusMessage,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 16),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
