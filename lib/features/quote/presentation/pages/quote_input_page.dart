import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'ai_analysis_page.dart';

class QuoteInputPage extends StatefulWidget {
  final String inputType; // 'manual', 'camera', 'audio'

  const QuoteInputPage({super.key, required this.inputType});

  @override
  State<QuoteInputPage> createState() => _QuoteInputPageState();
}

class _QuoteInputPageState extends State<QuoteInputPage> {
  final _textController = TextEditingController();
  final _clientController = TextEditingController();
  File? _selectedImage;
  final ImagePicker _picker = ImagePicker();
  bool _isRecording = false;

  @override
  void initState() {
    super.initState();
    if (widget.inputType == 'camera') {
      _pickImage();
    }
  }

  @override
  void dispose() {
    _textController.dispose();
    _clientController.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    final XFile? image = await _picker.pickImage(source: ImageSource.camera);
    if (image != null) {
      setState(() {
        _selectedImage = File(image.path);
      });
    }
  }

  void _analyze() {
    if (_textController.text.isEmpty && _selectedImage == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Por favor, ingresa algún detalle o foto')),
      );
      return;
    }

    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => AiAnalysisPage(
          inputType: widget.inputType,
          prompt: _textController.text,
          imagePath: _selectedImage?.path,
          clientName: _clientController.text.isEmpty ? 'Cliente Genérico' : _clientController.text,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(_getTitle()),
        elevation: 0,
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
      ),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (widget.inputType == 'camera' || _selectedImage != null)
                    _buildImageSection(theme),
                  
                  if (widget.inputType == 'audio')
                    _buildAudioSection(theme),

                  const SizedBox(height: 24),
                  const Text(
                    'Información del Cliente',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _clientController,
                    decoration: InputDecoration(
                      hintText: 'Nombre del cliente / Empresa',
                      prefixIcon: const Icon(Icons.person_outline),
                      filled: true,
                      fillColor: Colors.grey[100],
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),

                  const SizedBox(height: 24),
                  const Text(
                    'Detalles del trabajo',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _textController,
                    maxLines: 8,
                    decoration: InputDecoration(
                      hintText: _getHint(),
                      filled: true,
                      fillColor: Colors.grey[100],
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(24),
            child: SizedBox(
              width: double.infinity,
              height: 56,
              child: ElevatedButton(
                onPressed: _analyze,
                child: const Text('Generar Cotización con IA'),
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _getTitle() {
    switch (widget.inputType) {
      case 'manual': return 'Entrada Manual';
      case 'camera': return 'Foto del Trabajo';
      case 'audio': return 'Dictado por Voz';
      default: return 'Nueva Cotización';
    }
  }

  String _getHint() {
    switch (widget.inputType) {
      case 'manual': return 'Ej: Necesito un presupuesto para un closet de madera de 2x2 metros con 3 cajones...';
      case 'camera': return 'Describe lo que vemos en la foto para ayudar a la IA...';
      case 'audio': return 'La transcripción de tu audio aparecerá aquí...';
      default: return 'Escribe los detalles aquí...';
    }
  }

  Widget _buildImageSection(ThemeData theme) {
    return Column(
      children: [
        GestureDetector(
          onTap: _pickImage,
          child: Container(
            width: double.infinity,
            height: 200,
            decoration: BoxDecoration(
              color: Colors.grey[200],
              borderRadius: BorderRadius.circular(16),
              image: _selectedImage != null 
                ? DecorationImage(image: FileImage(_selectedImage!), fit: BoxFit.cover)
                : null,
            ),
            child: _selectedImage == null 
              ? const Icon(Icons.add_a_photo, size: 40, color: Colors.grey)
              : null,
          ),
        ),
        const SizedBox(height: 8),
        const Text('Toca para cambiar la foto', style: TextStyle(color: Colors.grey, fontSize: 12)),
      ],
    );
  }

  Widget _buildAudioSection(ThemeData theme) {
    return Center(
      child: Column(
        children: [
          GestureDetector(
            onTap: () {
              setState(() => _isRecording = !_isRecording);
              if (!_isRecording) {
                _textController.text = "Transcripción de ejemplo: Reparar filtración en baño principal y cambiar grifería.";
              }
            },
            child: Container(
              padding: const EdgeInsets.all(32),
              decoration: BoxDecoration(
                color: _isRecording ? Colors.red.withOpacity(0.1) : theme.primaryColor.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(
                _isRecording ? Icons.stop : Icons.mic,
                size: 48,
                color: _isRecording ? Colors.red : theme.primaryColor,
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            _isRecording ? 'Grabando... Toca para detener' : 'Toca para empezar a dictar',
            style: TextStyle(
              color: _isRecording ? Colors.red : Colors.grey,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}
