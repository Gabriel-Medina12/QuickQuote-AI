import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class QuoteService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // Guardar una nueva cotización
  Future<void> saveQuote(Map<String, dynamic> quoteData) async {
    try {
      final user = _auth.currentUser;
      if (user == null) return;

      await _firestore.collection('users').doc(user.uid).collection('quotes').add({
        ...quoteData,
        'createdAt': FieldValue.serverTimestamp(),
        'status': 'Pendiente', // Por defecto
      });
    } catch (e) {
      print('Error guardando cotización: $e');
      throw Exception('No se pudo guardar la cotización');
    }
  }

  // Obtener las cotizaciones más recientes
  Stream<QuerySnapshot> getRecentQuotes() {
    final user = _auth.currentUser;
    if (user == null) return const Stream.empty();

    return _firestore
        .collection('users')
        .doc(user.uid)
        .collection('quotes')
        .orderBy('createdAt', descending: true)
        .limit(10)
        .snapshots();
  }

  // Cambiar estado de una cotización (Aprobada/Rechazada)
  Future<void> updateQuoteStatus(String quoteId, String newStatus) async {
    final user = _auth.currentUser;
    if (user == null) return;

    await _firestore
        .collection('users')
        .doc(user.uid)
        .collection('quotes')
        .doc(quoteId)
        .update({'status': newStatus});
  }
}
