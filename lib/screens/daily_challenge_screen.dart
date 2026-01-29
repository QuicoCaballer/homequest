import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/app_providers.dart';
import '../services/database_service.dart';

/// Pantalla del Desafío Diario
/// Muestra un objeto aleatorio que el usuario debe encontrar en su casa
/// Al completarlo, suma puntos y completa una misión diaria
class DailyChallengeScreen extends ConsumerWidget {
  const DailyChallengeScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Obtener el desafío actual del día
    final challenge = ref.watch(dailyChallengeProvider);

    // ==========================================
    // CASO 1: No hay objetos en la app todavía
    // ==========================================
    if (challenge.itemId == null) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('Desafío del Día'),
        ),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Icono grande
                Icon(
                  Icons.inventory_2_outlined,
                  size: 100,
                  color: Colors.grey[400],
                ),
                const SizedBox(height: 24),

                // Mensaje principal
                Text(
                  'No hay desafíos disponibles',
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: Colors.grey[700],
                      ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 12),

                // Mensaje explicativo
                Text(
                  'Añade objetos a tus habitaciones para recibir desafíos diarios',
                  style: TextStyle(
                    fontSize: 16,
                    color: Colors.grey[600],
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 32),

                // Botón para volver
                FilledButton.icon(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.home),
                  label: const Text('Volver al inicio'),
                ),
              ],
            ),
          ),
        ),
      );
    }

    // ==========================================
    // CASO 2: Obtener datos del objeto del desafío
    // ==========================================
    final item = DatabaseService.getItem(challenge.itemId!);
    final room = item != null ? DatabaseService.getRoom(item.roomId) : null;

    // Si por alguna razón el objeto o habitación no existen
    if (item == null || room == null) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('Desafío del Día'),
        ),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.error_outline, size: 80, color: Colors.red[300]),
              const SizedBox(height: 16),
              const Text('Error al cargar el desafío'),
              const SizedBox(height: 16),
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Volver'),
              ),
            ],
          ),
        ),
      );
    }

    // ==========================================
    // CASO 3: Mostrar el desafío normalmente
    // ==========================================
    return Scaffold(
      appBar: AppBar(
        title: const Text('🎯 Desafío del Día'),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // ==========================================
            // SECCIÓN: Estado del desafío
            // ==========================================
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: challenge.completed
                      ? [Colors.green, Colors.green[700]!]
                      : [Colors.orange, Colors.deepOrange],
                ),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  Icon(
                    challenge.completed
                        ? Icons.check_circle
                        : Icons.search,
                    color: Colors.white,
                    size: 32,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      challenge.completed
                          ? '¡Desafío Completado!'
                          : 'Encuentra este objeto en tu casa',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // ==========================================
            // SECCIÓN: Imagen del objeto a encontrar
            // ==========================================
            Card(
              elevation: 4,
              clipBehavior: Clip.antiAlias,
              child: Column(
                children: [
                  // Imagen del objeto
                  if (item.imagePath != null)
                    Container(
                      height: 300,
                      width: double.infinity,
                      decoration: BoxDecoration(
                        image: DecorationImage(
                          image: FileImage(File(item.imagePath!)),
                          fit: BoxFit.cover,
                        ),
                      ),
                    )
                  else
                    // Si no tiene imagen, mostrar icono placeholder
                    Container(
                      height: 300,
                      width: double.infinity,
                      color: Colors.grey[200],
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            item.isContainer
                                ? Icons.inventory_2
                                : Icons.category,
                            size: 80,
                            color: Colors.grey[400],
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Sin foto',
                            style: TextStyle(
                              color: Colors.grey[600],
                              fontSize: 16,
                            ),
                          ),
                        ],
                      ),
                    ),

                  // Información del objeto
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Nombre del objeto
                        Text(
                          item.name,
                          style: Theme.of(context)
                              .textTheme
                              .headlineSmall
                              ?.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                        ),
                        const SizedBox(height: 8),

                        // Tipo de objeto (si es contenedor)
                        if (item.isContainer)
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: Theme.of(context)
                                  .colorScheme
                                  .primaryContainer,
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(Icons.inventory_2, size: 16),
                                const SizedBox(width: 4),
                                Text(
                                  'Contenedor',
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: Theme.of(context)
                                        .colorScheme
                                        .onPrimaryContainer,
                                  ),
                                ),
                              ],
                            ),
                          ),

                        const SizedBox(height: 12),


                        // Descripción si existe
                        if (item.description != null &&
                            item.description!.isNotEmpty) ...[
                          const SizedBox(height: 12),
                          Text(
                            item.description!,
                            style: TextStyle(
                              fontSize: 14,
                              color: Colors.grey[600],
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // ==========================================
            // SECCIÓN: Recompensa
            // ==========================================
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.amber[50],
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.amber),
              ),
              child: Row(
                children: [
                  const Text('💎', style: TextStyle(fontSize: 32)),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Recompensa',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                        Text(
                          '+20 puntos al completar este desafío',
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.grey[700],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // ==========================================
            // CAMPO: Escribir ubicación para verificar
            // ==========================================
            if (!challenge.completed)
              _ChallengeVerificationForm(
                correctRoomName: room.name,
                onSuccess: () {
                  // Completar el desafío (suma puntos y actualiza misión)
                  ref.read(dailyChallengeProvider.notifier).completeChallenge();
                  
                  // Actualizar progreso del usuario
                  ref.read(userProgressProvider.notifier).refresh();

                  // Mostrar confirmación
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('✅ ¡Desafío completado! +20 pts'),
                      backgroundColor: Colors.green,
                      duration: Duration(seconds: 3),
                    ),
                  );
                },
              )
            else
              // Mensaje de desafío ya completado
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.green[50],
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.green, width: 2),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.celebration,
                      color: Colors.green[700],
                      size: 28,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        '¡Ya completaste el desafío de hoy!\nVuelve mañana para uno nuevo.',
                        style: TextStyle(
                          color: Colors.green[800],
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ],
                ),
              ),

            const SizedBox(height: 16),

            // Botón para volver
            OutlinedButton.icon(
              onPressed: () => Navigator.pop(context),
              icon: const Icon(Icons.home),
              label: const Text('Volver al inicio'),
              style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.all(16),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ==========================================
// WIDGET: Formulario de verificación del desafío
// ==========================================
class _ChallengeVerificationForm extends StatefulWidget {
  final String correctRoomName;
  final VoidCallback onSuccess;

  const _ChallengeVerificationForm({
    required this.correctRoomName,
    required this.onSuccess,
  });

  @override
  State<_ChallengeVerificationForm> createState() => _ChallengeVerificationFormState();
}

class _ChallengeVerificationFormState extends State<_ChallengeVerificationForm> {
  final _controller = TextEditingController();
  bool _hasAttempted = false;
  bool _isCorrect = false;

  void _verifyAnswer() {
    setState(() {
      _hasAttempted = true;
      // Comparación case-insensitive y sin espacios extra
      _isCorrect = _controller.text.trim().toLowerCase() == 
                   widget.correctRoomName.trim().toLowerCase();
    });

    if (_isCorrect) {
      // Esperar un momento para mostrar el éxito antes de ejecutar callback
      Future.delayed(const Duration(milliseconds: 500), () {
        widget.onSuccess();
      });
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Instrucciones
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.blue[50],
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.blue),
          ),
          child: Row(
            children: [
              Icon(Icons.info, color: Colors.blue[700]),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  'Escribe el nombre de la habitación donde encontraste el objeto',
                  style: TextStyle(
                    color: Colors.blue[900],
                    fontSize: 14,
                  ),
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 16),

        // Campo de texto
        TextField(
          controller: _controller,
          enabled: !_hasAttempted,
          decoration: InputDecoration(
            labelText: '¿Dónde está el objeto?',
            hintText: 'Escribe el nombre de la habitación',
            border: const OutlineInputBorder(),
            prefixIcon: const Icon(Icons.room),
            suffixIcon: _hasAttempted
                ? Icon(
                    _isCorrect ? Icons.check_circle : Icons.cancel,
                    color: _isCorrect ? Colors.green : Colors.red,
                  )
                : null,
          ),
          textCapitalization: TextCapitalization.sentences,
          onSubmitted: (_) => !_hasAttempted ? _verifyAnswer() : null,
        ),

        const SizedBox(height: 16),

        // Botón verificar o mensaje
        if (!_hasAttempted)
          FilledButton.icon(
            onPressed: _verifyAnswer,
            icon: const Icon(Icons.check_circle),
            label: const Text('Verificar'),
            style: FilledButton.styleFrom(
              padding: const EdgeInsets.all(16),
              minimumSize: const Size(double.infinity, 56),
            ),
          )
        else if (_isCorrect)
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.green[50],
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.green, width: 2),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.celebration, color: Colors.green[700]),
                const SizedBox(width: 12),
                Text(
                  '¡Correcto! Objeto encontrado',
                  style: TextStyle(
                    color: Colors.green[800],
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
              ],
            ),
          )
        else
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.red[50],
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.red, width: 2),
            ),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.close, color: Colors.red[700]),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'Incorrecto. El objeto estaba en: ${widget.correctRoomName}',
                        style: TextStyle(
                          color: Colors.red[800],
                          fontWeight: FontWeight.bold,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  'Solo tenías una oportunidad. Vuelve mañana para un nuevo desafío.',
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.red[700],
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
      ],
    );
  }
}