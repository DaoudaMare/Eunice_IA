import 'dart:convert';
import 'package:http/http.dart' as http;

class GeminiService {
  // ⚠️ ATTENTION : Déplacez cette clé dans un fichier de configuration sécurisé
  static const String _apiKey = "Your API_KEY here";
  static const String _baseUrl =
      "https://generativelanguage.googleapis.com/v1beta/models/gemini-2.0-flash-exp:generateContent";

  /// Envoie un message à Gemini et retourne la réponse
  static Future<String> sendMessage(String question) async {
    try {
      final Uri url = Uri.parse("$_baseUrl?key=$_apiKey");

      final response = await http.post(
        url,
        headers: {
          "Content-Type": "application/json",
        },
        body: jsonEncode({
          "contents": [
            {
              "parts": [
                {"text": question}
              ]
            }
          ],
          "generationConfig": {
            "temperature": 0.7,
            "topK": 40,
            "topP": 0.95,
            "maxOutputTokens": 1024,
          },
          "safetySettings": [
            {
              "category": "HARM_CATEGORY_HARASSMENT",
              "threshold": "BLOCK_MEDIUM_AND_ABOVE"
            },
            {
              "category": "HARM_CATEGORY_HATE_SPEECH",
              "threshold": "BLOCK_MEDIUM_AND_ABOVE"
            },
            {
              "category": "HARM_CATEGORY_SEXUALLY_EXPLICIT",
              "threshold": "BLOCK_MEDIUM_AND_ABOVE"
            },
            {
              "category": "HARM_CATEGORY_DANGEROUS_CONTENT",
              "threshold": "BLOCK_MEDIUM_AND_ABOVE"
            }
          ]
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);

        if (data["candidates"] == null || data["candidates"].isEmpty) {
          return "Désolé, je n'ai pas pu générer de réponse pour cette question.";
        }

        final candidate = data["candidates"][0];
        if (candidate["content"] == null ||
            candidate["content"]["parts"] == null ||
            candidate["content"]["parts"].isEmpty) {
          return "Réponse vide reçue de Gemini.";
        }

        final String reply = candidate["content"]["parts"][0]["text"] ??
            "Pas de réponse disponible.";
        return reply.trim();
      } else {
        final errorData = jsonDecode(response.body);
        final errorMessage =
            errorData["error"]?["message"] ?? "Erreur inconnue";

        switch (response.statusCode) {
          case 400:
            return "Erreur de requête : $errorMessage";
          case 401:
            return "Clé API invalide ou expirée.";
          case 403:
            return "Accès refusé. Vérifiez vos permissions API.";
          case 429:
            return "Trop de requêtes. Veuillez réessayer plus tard.";
          case 500:
            return "Erreur serveur Gemini. Réessayez plus tard.";
          default:
            return "Erreur API Gemini (${response.statusCode}): $errorMessage";
        }
      }
    } catch (e) {
      if (e.toString().contains('SocketException') ||
          e.toString().contains('TimeoutException')) {
        return "Erreur de connexion. Vérifiez votre connexion internet.";
      }
      return "Erreur inattendue : ${e.toString()}";
    }
  }

  static Future<bool> testConnection() async {
    try {
      final response = await sendMessage("Bonjour");
      return !response.startsWith("Erreur");
    } catch (e) {
      return false;
    }
  }

  static Future<String> sendMessageWithContext(
      String systemPrompt, String userMessage) async {
    final fullPrompt =
        "$systemPrompt\n\nUtilisateur : $userMessage\nAssistant :";
    return await sendMessage(fullPrompt);
  }
}
