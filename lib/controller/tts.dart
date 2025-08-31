import 'package:flutter_tts/flutter_tts.dart';

class TTSService {
  static final FlutterTts _flutterTts = FlutterTts();
  
  // Fonction pour dire une phrase
  static Future<void> direPhrase(String phrase) async {
    try {
      // Configuration optionnelle
      await _flutterTts.setLanguage("fr-FR"); // Français
      await _flutterTts.setSpeechRate(0.5); // Vitesse de parole (0.0 à 1.0)
      await _flutterTts.setVolume(1.0); // Volume (0.0 à 1.0)
      await _flutterTts.setPitch(1.0); // Ton (0.5 à 2.0)
      
      // Prononcer la phrase
      await _flutterTts.speak(phrase);
    } catch (e) {
      print("Erreur TTS: $e");
    }
  }
  
  // Fonction pour arrêter la lecture
  static Future<void> arreter() async {
    await _flutterTts.stop();
  }
  
  // Fonction pour mettre en pause
  static Future<void> pauser() async {
    await _flutterTts.pause();
  }
}

// Exemple d'utilisation