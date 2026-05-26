import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../../core/services/ai_service.dart';
import '../../data/pdf_service.dart';
import '../../data/quote_service.dart';

class AiAnalysisPage extends StatefulWidget {
  final String inputType;
  final String prompt;
  final String clientName;
  final String? imagePath;

  const AiAnalysisPage({
    super.key, 
    required this.inputType,
    required this.prompt,
    required this.clientName,
    this.imagePath,
  });

  @override
  State<AiAnalysisPage> createState() => _AiAnalysisPageState();
}

class _AiAnalysisPageState extends State<AiAnalysisPage> with SingleTickerProviderStateMixin {
  bool _isAnalyzing = true;
  late AnimationController _pulseController;
  late Animation<double> _pulseAnimation;
  
  final AiService _aiService = AiService();
  final QuoteService _quoteService = QuoteService();
  Map<String, dynamic>? _quoteData;
  String? _errorMessage;
  String? _savedDocId; // Para saber si ya se guardó

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..repeat(reverse: true);
    
    _pulseAnimation = Tween<double>(begin: 0.8, end: 1.2).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );

    _generateQuote();
  }

  Future<void> _generateQuote() async {
    try {
      final result = await _aiService.analyzeJobRequest(widget.prompt);
      if (mounted) {
        setState(() {
          _quoteData = result;
          _isAnalyzing = false;
        });
        // Guardar automáticamente al generar
        _saveOrUpdateQuote();
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _errorMessage = e.toString();
          _isAnalyzing = false;
        });
      }
    }
  }

  Future<void> _saveOrUpdateQuote() async {
    if (_quoteData == null) return;
    try {
      // Incluir el nombre del cliente en los datos a guardar
      _quoteData!['clientName'] = widget.clientName;
      await _quoteService.saveQuote(_quoteData!);
      print("Cotización guardada para el cliente: ${widget.clientName}");
    } catch (e) {
      print("Error guardando: $e");
    }
  }

  void _recalculateTotal() {
    if (_quoteData == null) return;

    double total = 0;
    
    final materials = _quoteData!['materials'] as List<dynamic>? ?? [];
    for (var m in materials) {
      final priceStr = m['estimatedPrice'].toString().replaceAll(RegExp(r'[^\d.]'), '');
      total += double.tryParse(priceStr) ?? 0;
    }

    final labor = _quoteData!['labor'] as List<dynamic>? ?? [];
    for (var l in labor) {
      final priceStr = l['estimatedPrice'].toString().replaceAll(RegExp(r'[^\d.]'), '');
      total += double.tryParse(priceStr) ?? 0;
    }

    setState(() {
      _quoteData!['totalCost'] = "\$${total.toStringAsFixed(2)}";
    });
  }

  void _editTitle() {
    final controller = TextEditingController(text: _quoteData?['title']);
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Editar Título'),
        content: TextField(controller: controller, decoration: const InputDecoration(labelText: 'Nombre del proyecto')),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancelar')),
          ElevatedButton(
            onPressed: () {
              setState(() => _quoteData!['title'] = controller.text);
              Navigator.pop(context);
            },
            child: const Text('Guardar'),
          ),
        ],
      ),
    );
  }

  void _editItem(int index, bool isMaterial) {
    final listKey = isMaterial ? 'materials' : 'labor';
    final item = _quoteData![listKey][index];
    
    final nameController = TextEditingController(text: item['name']);
    final detailController = TextEditingController(text: isMaterial ? item['quantity'] : item['description']);
    final priceController = TextEditingController(text: item['estimatedPrice'].toString().replaceAll(RegExp(r'[^\d.]'), ''));

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(isMaterial ? 'Editar Material' : 'Editar Mano de Obra'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: nameController, decoration: const InputDecoration(labelText: 'Nombre')),
            TextField(controller: detailController, decoration: InputDecoration(labelText: isMaterial ? 'Cantidad' : 'Descripción')),
            TextField(controller: priceController, decoration: const InputDecoration(labelText: 'Precio (solo números)'), keyboardType: TextInputType.number),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancelar')),
          ElevatedButton(
            onPressed: () {
              setState(() {
                _quoteData![listKey][index] = {
                  'name': nameController.text,
                  isMaterial ? 'quantity' : 'description': detailController.text,
                  'estimatedPrice': "\$${priceController.text}",
                };
              });
              _recalculateTotal();
              Navigator.pop(context);
            },
            child: const Text('Guardar'),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black87),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          _isAnalyzing ? 'Analizando...' : 'Presupuesto Generado',
          style: theme.textTheme.titleLarge,
        ),
      ),
      body: _buildBody(theme),
      bottomNavigationBar: _isAnalyzing || _errorMessage != null ? null : _buildBottomActions(theme),
    );
  }

  Widget _buildBody(ThemeData theme) {
    if (_isAnalyzing) {
      return _buildAnalyzingState(theme);
    }
    
    if (_errorMessage != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error_outline, color: Colors.red, size: 64),
              const SizedBox(height: 16),
              Text(
                'Ocurrió un error',
                style: theme.textTheme.titleLarge,
              ),
              const SizedBox(height: 8),
              Text(
                _errorMessage!,
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.grey),
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: () {
                  setState(() {
                    _isAnalyzing = true;
                    _errorMessage = null;
                  });
                  _generateQuote();
                },
                child: const Text('Reintentar'),
              ),
            ],
          ),
        ),
      );
    }
    
    return _buildResultState(theme, _quoteData!);
  }

  Widget _buildAnalyzingState(ThemeData theme) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          ScaleTransition(
            scale: _pulseAnimation,
            child: Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: theme.primaryColor.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: theme.primaryColor,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: theme.primaryColor.withOpacity(0.3),
                      blurRadius: 20,
                      spreadRadius: 5,
                    ),
                  ],
                ),
                child: const Icon(Icons.auto_awesome, color: Colors.white, size: 64),
              ),
            ),
          ),
          const SizedBox(height: 48),
          Text(
            'QuickQuote AI está trabajando...',
            style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          Text(
            'Conectando con Gemini...\nExtrayendo materiales...\nEstimando costos...',
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.grey[600], height: 1.8),
          ),
        ],
      ),
    );
  }

  Widget _buildResultState(ThemeData theme, Map<String, dynamic> data) {
    final materials = data['materials'] as List<dynamic>? ?? [];
    final labor = data['labor'] as List<dynamic>? ?? [];

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header Card
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF0F172A), Color(0xFF1E293B)],
              ),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: InkWell(
                        onTap: _editTitle,
                        child: Text(
                          data['title'] ?? 'Trabajo sin título',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: const Row(
                        children: [
                          Icon(Icons.auto_awesome, color: Colors.white, size: 16),
                          SizedBox(width: 4),
                          Text('IA Gemini', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12)),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Text(
                  'Tiempo estimado: ${data['estimatedTime'] ?? 'No especificado'}',
                  style: const TextStyle(color: Colors.white70),
                ),
                const SizedBox(height: 24),
                const Text(
                  'TOTAL ESTIMADO',
                  style: TextStyle(color: Colors.white54, fontSize: 12, fontWeight: FontWeight.bold),
                ),
                Text(
                  data['totalCost'] ?? '\$0.00',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 36,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
          
          const SizedBox(height: 32),
          
          if (materials.isNotEmpty) ...[
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Materiales Sugeridos',
                  style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
                ),
                IconButton(
                  icon: const Icon(Icons.edit_outlined),
                  onPressed: () {
                    // Abrir editor masivo o simplemente mostrar mensaje
                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Toca cada ítem para editarlo individualmente')));
                  },
                ),
              ],
            ),
            const SizedBox(height: 12),
            ...materials.asMap().entries.map((entry) => InkWell(
              onTap: () => _editItem(entry.key, true),
              child: _buildItemRow(
                entry.value['name'] ?? '',
                entry.value['quantity'] ?? '',
                entry.value['estimatedPrice'] ?? '',
              ),
            )),
            const SizedBox(height: 24),
          ],
          
          if (labor.isNotEmpty) ...[
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Mano de Obra & Otros',
                  style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
                ),
                IconButton(
                  icon: const Icon(Icons.edit_outlined),
                  onPressed: () {
                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Toca cada ítem para editarlo individualmente')));
                  },
                ),
              ],
            ),
            const SizedBox(height: 12),
            ...labor.asMap().entries.map((entry) => InkWell(
              onTap: () => _editItem(entry.key, false),
              child: _buildItemRow(
                entry.value['name'] ?? '',
                entry.value['description'] ?? '',
                entry.value['estimatedPrice'] ?? '',
              ),
            )),
          ],
        ],
      ),
    );
  }

  Widget _buildItemRow(String title, String subtitle, String price) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.grey[200],
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Icon(Icons.inventory_2_outlined, size: 20, color: Colors.grey),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
                Text(subtitle, style: TextStyle(color: Colors.grey[600], fontSize: 13)),
              ],
            ),
          ),
          Text(price, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
        ],
      ),
    );
  }

  Widget _buildBottomActions(ThemeData theme) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, -5),
          ),
        ],
      ),
      child: SafeArea(
        child: Row(
          children: [
            Expanded(
              child: OutlinedButton(
                onPressed: () {},
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  side: BorderSide(color: theme.primaryColor),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                child: Text('Editar Manual', style: TextStyle(color: theme.primaryColor, fontWeight: FontWeight.bold)),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: ElevatedButton(
                onPressed: () async {
                  if (_quoteData != null) {
                    // Obtener datos del negocio antes de generar
                    String? bName;
                    String? lBase64;
                    try {
                      final user = FirebaseAuth.instance.currentUser;
                      final doc = await FirebaseFirestore.instance.collection('users').doc(user?.uid).get();
                      final data = doc.data();
                      bName = data?['businessName'];
                      lBase64 = data?['logoBase64'];
                    } catch (_) {}
                    
                    PdfService.generateAndSharePdf(_quoteData!, businessName: bName, logoBase64: lBase64);
                  }
                },
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  backgroundColor: theme.primaryColor,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                child: const Text('Generar PDF', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
