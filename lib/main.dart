import 'package:advanced_mobile_ia_assistant/controller/tts.dart';
import 'package:advanced_mobile_ia_assistant/interfaces/widgets/overlayEntry.dart';
import 'package:advanced_mobile_ia_assistant/controller/geminiService.dart';
import 'package:awesome_ripple_animation/awesome_ripple_animation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_overlay_window/flutter_overlay_window.dart';
import 'package:flutter_tts/flutter_tts.dart';

void main() {
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Assistant IA',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        useMaterial3: true,
      ),
      home: HomeScreen(),
    );
  }
}

class HomeScreen extends StatefulWidget {
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  bool isLoading = false;
  String statusMessage = '';

  void _launchOverlay() async {
    setState(() {
      isLoading = true;
      statusMessage = 'Vérification des permissions...';
    });

    try {
      await TTSService.direPhrase("Bonjour, comment allez-vous ?");

      FlutterTts tts = FlutterTts();
      await tts.setLanguage("fr-FR");
      await tts.speak(
          "Bonjour ! Je suis votre assistant IA. Je m'appelle Eunice, Comment puis-je vous aider ?");

      // Vérifier si l'overlay est déjà actif
      if (await FlutterOverlayWindow.isActive()) {
        setState(() {
          statusMessage = 'Assistant déjà actif';
          isLoading = false;
        });
        return;
      }

      // Demander la permission si nécessaire
      bool? isPermissionGranted =
          await FlutterOverlayWindow.isPermissionGranted();
      if (isPermissionGranted != true) {
        setState(() {
          statusMessage = 'Demande de permission...';
        });
        bool? permissionResult = await FlutterOverlayWindow.requestPermission();
        if (permissionResult != true) {
          setState(() {
            statusMessage =
                'Permission refusée. Veuillez accorder la permission pour continuer.';
            isLoading = false;
          });
          return;
        }
      }

      setState(() {
        statusMessage = 'Lancement de l\'assistant...';
      });

      // Configuration optimisée de l'overlay
      await FlutterOverlayWindow.showOverlay(
        height: 200, // Commence petit (cercle)
        width: 200, // Commence petit (cercle)
        alignment: OverlayAlignment.centerRight,
        flag: OverlayFlag.focusPointer, // Permet l'interaction avec le clavier
        enableDrag: true,
        overlayTitle: "Assistant IA Eunice",
        overlayContent: "Chat IA avec Gemini",
        visibility: NotificationVisibility.visibilityPublic,
        positionGravity: PositionGravity.right,
      );

      setState(() {
        statusMessage = 'Assistant Eunice lancé avec succès !';
        isLoading = false;
      });
    } catch (e) {
      setState(() {
        statusMessage = 'Erreur: $e';
        isLoading = false;
      });
      print('Erreur lors du lancement de l\'overlay: $e');
    }
  }

  void _retryLaunch() {
    _launchOverlay();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade100,
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: EdgeInsets.all(30),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                // Logo/Icône
                Container(
                  width: 120,
                  height: 120,
                  decoration: BoxDecoration(
                    color: Colors.blue,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        blurRadius: 20,
                        color: Colors.blue.withOpacity(0.3),
                        offset: Offset(0, 8),
                      )
                    ],
                  ),
                  child: RippleAnimation(
                    repeat: true,
                    size: Size(20, 10),
                    color: Colors.blue,
                    minRadius: 45,
                    ripplesCount: 6,
                    child: Icon(
                      Icons.smart_toy,
                      size: 60,
                      color: Colors.white,
                    ),
                  ),
                ),
                SizedBox(height: 40),

                // Titre
                Text(
                  'Assistant Eunice',
                  style: TextStyle(
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                    color: Colors.grey.shade800,
                  ),
                ),
                SizedBox(height: 10),
                Text(
                  'Votre assistant IA',
                  style: TextStyle(
                    fontSize: 16,
                    color: Colors.grey.shade600,
                  ),
                ),
                SizedBox(height: 50),

                ElevatedButton.icon(
                  onPressed: isLoading ? null : _launchOverlay,
                  icon: Icon(Icons.chat_bubble_outline),
                  label: Text('Lancer Eunice'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blue,
                    foregroundColor: Colors.white,
                    padding: EdgeInsets.symmetric(horizontal: 30, vertical: 18),
                    textStyle:
                        TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(30),
                    ),
                  ),
                ),
                SizedBox(height: 30),

                // Indicateur de chargement
                if (isLoading) ...[
                  CircularProgressIndicator(
                    valueColor: AlwaysStoppedAnimation<Color>(Colors.blue),
                  ),
                  SizedBox(height: 20),
                ],

                // Message de statut
                if (statusMessage.isNotEmpty)
                  Container(
                    padding: EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: isLoading
                          ? Colors.blue.shade50
                          : (statusMessage.contains('Erreur') ||
                                  statusMessage.contains('refusée'))
                              ? Colors.red.shade50
                              : Colors.green.shade50,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: isLoading
                            ? Colors.blue.shade200
                            : (statusMessage.contains('Erreur') ||
                                    statusMessage.contains('refusée'))
                                ? Colors.red.shade200
                                : Colors.green.shade200,
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          isLoading
                              ? Icons.info_outline
                              : (statusMessage.contains('Erreur') ||
                                      statusMessage.contains('refusée'))
                                  ? Icons.error_outline
                                  : Icons.check_circle_outline,
                          color: isLoading
                              ? Colors.blue.shade700
                              : (statusMessage.contains('Erreur') ||
                                      statusMessage.contains('refusée'))
                                  ? Colors.red.shade700
                                  : Colors.green.shade700,
                        ),
                        SizedBox(width: 10),
                        Flexible(
                          child: Text(
                            statusMessage,
                            style: TextStyle(
                              color: isLoading
                                  ? Colors.blue.shade700
                                  : (statusMessage.contains('Erreur') ||
                                          statusMessage.contains('refusée'))
                                      ? Colors.red.shade700
                                      : Colors.green.shade700,
                              fontWeight: FontWeight.w500,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ),
                      ],
                    ),
                  ),

                // Bouton de retry si erreur
                if (!isLoading &&
                    (statusMessage.contains('Erreur') ||
                        statusMessage.contains('refusée'))) ...[
                  SizedBox(height: 20),
                  ElevatedButton.icon(
                    onPressed: _retryLaunch,
                    icon: Icon(Icons.refresh),
                    label: Text('Réessayer'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blue,
                      foregroundColor: Colors.white,
                      padding:
                          EdgeInsets.symmetric(horizontal: 30, vertical: 15),
                    ),
                  ),
                ],

                // Instructions
                if (!isLoading && statusMessage.contains('succès')) ...[
                  SizedBox(height: 20),
                  Container(
                    padding: EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.grey.shade50,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Column(
                      children: [
                        Text(
                          '🎉 Eunice est maintenant active !',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: Colors.grey.shade800,
                            fontSize: 16,
                          ),
                        ),
                        SizedBox(height: 8),
                        Text(
                          '• Regardez sur le côté droit de votre écran\n• Tapez sur le cercle bleu pour ouvrir le chat\n• Le clavier apparaîtra automatiquement',
                          textAlign: TextAlign.left,
                          style: TextStyle(
                            color: Colors.grey.shade600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// Point d'entrée pour l'overlay
@pragma('vm:entry-point')
void overlayMain() {
  runApp(
    MaterialApp(
      debugShowCheckedModeBanner: false,
      home: Material(
        type: MaterialType.transparency,
        child: OverlayEntryWidget(),
      ),
    ),
  );
}
