import 'dart:convert';
import 'package:google_generative_ai/google_generative_ai.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AiService {
  // API Key proporcionada por el usuario
  static const String _apiKey = 'AIzaSyAq1w0xNp1JPGRcAGddSLMQbCPmUYFMgS0';
  
  late final GenerativeModel _model;

  AiService() {
    _model = GenerativeModel(
      model: 'gemini-2.5-flash',
      apiKey: _apiKey,
    );
  }

  Future<Map<String, dynamic>> analyzeJobRequest(String input) async {
    // 1. Obtener datos del perfil del usuario de Firestore para personalizar la IA
    String businessContext = "";
    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user != null) {
        final doc = await FirebaseFirestore.instance.collection('users').doc(user.uid).get();
        if (doc.exists) {
          final data = doc.data()!;
          final settings = data['settings'] ?? {};
          businessContext = """
CONTEXTO DEL NEGOCIO (Usa estos parámetros para calcular):
- Industria: ${data['industry'] ?? 'General'}
- Moneda: ${data['currency'] ?? 'USD'}
- Margen de ganancia sugerido: ${settings['profitMargin'] ?? 30}%
- Impuestos: ${settings['includeTax'] ?? false ? 'Incluir en el precio' : 'No incluir'}
- Cobro de mano de obra: ${settings['chargeLaborByHour'] ?? true ? 'Por hora' : 'Por proyecto'}
""";
        }
      }
    } catch (e) {
      print('Error obteniendo contexto de usuario: $e');
    }

    try {
      final prompt = '''
Eres QuickQuote AI, un asistente experto para profesionales en la industria: ${businessContext.contains('Industria') ? 'especificada' : 'servicios profesionales'}.
$businessContext

Tu objetivo es tomar la descripción de un trabajo y generar una cotización estructurada, realista y profesional.
Asegúrate de que los precios reflejen el mercado actual y el contexto del negocio mencionado arriba.

Devuelve EXCLUSIVAMENTE un JSON válido con la siguiente estructura:
{
  "title": "Título corto y profesional del trabajo",
  "estimatedTime": "Ej: 3 días",
  "totalCost": "Ej: \$1,250.00",
  "materials": [
    {"name": "Nombre del material", "quantity": "Cantidad", "estimatedPrice": "Precio estimado"}
  ],
  "labor": [
    {"name": "Concepto de mano de obra", "description": "Detalle", "estimatedPrice": "Precio"}
  ]
}

Descripción del trabajo a cotizar:
"$input"
''';

      final content = [Content.text(prompt)];
      final response = await _model.generateContent(content);
      
      String responseText = response.text ?? '{}';
      responseText = responseText.replaceAll('```json', '').replaceAll('```', '').trim();
      
      return jsonDecode(responseText);
    } catch (e) {
      print('Error en AiService: $e');
      throw Exception('No se pudo generar la cotización. Revisa tu conexión.');
    }
  }
}
