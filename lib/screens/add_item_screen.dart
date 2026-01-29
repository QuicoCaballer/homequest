import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:uuid/uuid.dart';
import '../models/item.dart';
import '../providers/app_providers.dart';

class AddItemScreen extends ConsumerStatefulWidget {
  final String roomId;
  final String? parentContainerId;

  const AddItemScreen({
    Key? key,
    required this.roomId,
    this.parentContainerId,
  }) : super(key: key);

  @override
  ConsumerState<AddItemScreen> createState() => _AddItemScreenState();
}

class _AddItemScreenState extends ConsumerState<AddItemScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _colorController = TextEditingController();
  final _purchaseYearController = TextEditingController();
  final _specificationsController = TextEditingController();
  
  String? _imagePath;
  int _itemType = 0;
  String? _condition = 'Nuevo'; // Valor por defecto
  final _imagePicker = ImagePicker();

  Future<void> _pickImage() async {
    try {
      final pickedFile = await _imagePicker.pickImage(
        source: ImageSource.camera,
        maxWidth: 1024,
        maxHeight: 1024,
        imageQuality: 85,
      );

      if (pickedFile != null) {
        setState(() {
          _imagePath = pickedFile.path;
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error al abrir cámara: ${e.toString()}'),
            backgroundColor: Colors.orange,
            action: SnackBarAction(
              label: 'Usar Galería',
              onPressed: _pickFromGallery,
            ),
          ),
        );
      }
    }
  }

  Future<void> _pickFromGallery() async {
    final pickedFile = await _imagePicker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 1024,
      maxHeight: 1024,
      imageQuality: 85,
    );

    if (pickedFile != null) {
      setState(() {
        _imagePath = pickedFile.path;
      });
    }
  }

  void _saveItem() {
    if (_formKey.currentState!.validate()) {
      final item = Item(
        id: const Uuid().v4(),
        name: _nameController.text.trim(),
        description: _descriptionController.text.trim().isEmpty
            ? null
            : _descriptionController.text.trim(),
        imagePath: _imagePath,
        createdAt: DateTime.now(),
        roomId: widget.roomId,
        itemType: _itemType,
        parentContainerId: widget.parentContainerId,
        color: _colorController.text.trim().isEmpty ? null : _colorController.text.trim(),
        purchaseYear: _purchaseYearController.text.trim().isEmpty 
            ? null 
            : int.tryParse(_purchaseYearController.text.trim()),
        condition: _condition,
        specifications: _specificationsController.text.trim().isEmpty 
            ? null 
            : _specificationsController.text.trim(),
      );

      ref.read(itemsProvider.notifier).addItem(item);
      ref.read(userProgressProvider.notifier).refresh();

      Navigator.pop(context);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            widget.parentContainerId != null
                ? '✅ ${_itemType == 1 ? "Contenedor" : "Objeto"} "${item.name}" añadido al contenedor (+10 pts)'
                : '✅ ${_itemType == 1 ? "Contenedor" : "Objeto"} "${item.name}" añadido (+10 pts)',
          ),
          backgroundColor: Colors.green,
          duration: const Duration(seconds: 2),
        ),
      );
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    _colorController.dispose();
    _purchaseYearController.dispose();
    _specificationsController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Nuevo Objeto'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            if (widget.parentContainerId == null) ...[
              const Text(
                'Tipo de elemento',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              
              SegmentedButton<int>(
                segments: const [
                  ButtonSegment(
                    value: 0,
                    label: Text('Objeto'),
                    icon: Icon(Icons.category),
                  ),
                  ButtonSegment(
                    value: 1,
                    label: Text('Contenedor'),
                    icon: Icon(Icons.inventory_2),
                  ),
                ],
                selected: {_itemType},
                onSelectionChanged: (Set<int> newSelection) {
                  setState(() {
                    _itemType = newSelection.first;
                  });
                },
              ),

              const SizedBox(height: 16),

            // ==========================================
            // SECCIÓN: Campos estructurados
            // ==========================================
            const Text(
              'Información del objeto',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),

            // Color
            TextFormField(
              controller: _colorController,
              decoration: const InputDecoration(
                labelText: 'Color (opcional)',
                hintText: 'Ej: Rojo, Azul, Negro...',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.palette),
              ),
              textCapitalization: TextCapitalization.sentences,
            ),

            const SizedBox(height: 12),

            // Año de compra
            TextFormField(
              controller: _purchaseYearController,
              decoration: const InputDecoration(
                labelText: 'Año de compra (opcional)',
                hintText: 'Ej: 2023',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.calendar_today),
              ),
              keyboardType: TextInputType.number,
              validator: (value) {
                if (value != null && value.isNotEmpty) {
                  final year = int.tryParse(value);
                  if (year == null || year < 1900 || year > DateTime.now().year) {
                    return 'Introduce un año válido';
                  }
                }
                return null;
              },
            ),

            const SizedBox(height: 12),

            // Estado/Condición
            DropdownButtonFormField<String>(
              value: _condition,
              decoration: const InputDecoration(
                labelText: 'Estado',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.star),
              ),
              items: const [
                DropdownMenuItem(value: 'Nuevo', child: Text('Nuevo')),
                DropdownMenuItem(value: 'Como nuevo', child: Text('Como nuevo')),
                DropdownMenuItem(value: 'Usado - Buen estado', child: Text('Usado - Buen estado')),
                DropdownMenuItem(value: 'Usado - Estado regular', child: Text('Usado - Estado regular')),
                DropdownMenuItem(value: 'Deteriorado', child: Text('Deteriorado')),
              ],
              onChanged: (value) {
                setState(() {
                  _condition = value;
                });
              },
            ),

            const SizedBox(height: 12),

            // Especificaciones adicionales
            TextFormField(
              controller: _specificationsController,
              decoration: const InputDecoration(
                labelText: 'Especificaciones (opcional)',
                hintText: 'Marca, modelo, características...',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.info_outline),
              ),
              maxLines: 2,
              textCapitalization: TextCapitalization.sentences,
            ),

            const SizedBox(height: 16),

              if (_itemType == 1)
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.blue[50],
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.blue),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.info, color: Colors.blue[700]),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Los contenedores pueden tener objetos dentro (ej: caja, armario, cajón)',
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.blue[900],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

              const SizedBox(height: 24),
            ] else ...[
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.green[50],
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.green),
                ),
                child: Row(
                  children: [
                    Icon(Icons.inventory_2, color: Colors.green[700]),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Este objeto se añadirá dentro del contenedor',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.green[900],
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
            ],

            TextFormField(
              controller: _nameController,
              decoration: const InputDecoration(
                labelText: 'Nombre *',
                hintText: 'Ej: Llaves del coche, Caja de herramientas...',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.label),
              ),
              textCapitalization: TextCapitalization.sentences,
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Por favor, introduce un nombre';
                }
                return null;
              },
            ),

            const SizedBox(height: 16),

            TextFormField(
              controller: _descriptionController,
              decoration: const InputDecoration(
                labelText: 'Descripción (opcional)',
                hintText: 'Detalles adicionales del objeto...',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.description),
              ),
              maxLines: 3,
              textCapitalization: TextCapitalization.sentences,
            ),

            const SizedBox(height: 24),

            const Text(
              'Foto del objeto (opcional)',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),

            if (_imagePath != null)
              Container(
                height: 200,
                margin: const EdgeInsets.only(bottom: 16),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  image: DecorationImage(
                    image: FileImage(File(_imagePath!)),
                    fit: BoxFit.cover,
                  ),
                ),
              ),

            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _pickImage,
                    icon: const Icon(Icons.camera_alt),
                    label: const Text('Cámara'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _pickFromGallery,
                    icon: const Icon(Icons.photo_library),
                    label: const Text('Galería'),
                  ),
                ),
              ],
            ),

            if (_imagePath != null) ...[
              const SizedBox(height: 8),
              TextButton.icon(
                onPressed: () {
                  setState(() {
                    _imagePath = null;
                  });
                },
                icon: const Icon(Icons.delete),
                label: const Text('Eliminar foto'),
                style: TextButton.styleFrom(
                  foregroundColor: Colors.red,
                ),
              ),
            ],

            const SizedBox(height: 32),

            FilledButton.icon(
              onPressed: _saveItem,
              icon: const Icon(Icons.save),
              label: Text(
                _itemType == 1 ? 'Guardar Contenedor' : 'Guardar Objeto',
              ),
              style: FilledButton.styleFrom(
                padding: const EdgeInsets.all(16),
              ),
            ),

            const SizedBox(height: 8),

            Center(
              child: Text(
                '💎 Ganarás 10 puntos al añadir este ${_itemType == 1 ? "contenedor" : "objeto"}',
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey[600],
                  fontStyle: FontStyle.italic,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}