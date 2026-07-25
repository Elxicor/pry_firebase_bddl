import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/chat_provider.dart';
import '../themes/app_theme.dart';
import '../../domain/models/mensaje.dart';

class ChatView extends ConsumerStatefulWidget {
  const ChatView({super.key});

  @override
  ConsumerState<ChatView> createState() => _ChatViewState();
}

class _ChatViewState extends ConsumerState<ChatView> {
  late final TextEditingController _controller;
  final ScrollController _scrollController = ScrollController();
  
  // Nombre de usuario por defecto
  String _usuario = 'Erick';

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController();
  }

  @override
  void dispose() {
    _controller.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollToBottom() {
    if (_scrollController.hasClients) {
      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent + 100,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    }
  }

  void _enviar() {
    final texto = _controller.text.trim();

    if (texto.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text(
            '⚠️ Escribe algo antes de transmitir el mensaje',
            style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
          ),
          backgroundColor: AppTheme.neonPink,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      );
      return;
    }

    final service = ref.read(firebaseServiceProvider);
    service.enviarMensaje(
      Mensaje(
        texto: texto,
        autor: _usuario,
        timestamp: DateTime.now().millisecondsSinceEpoch,
      ),
    );

    _controller.clear();
    Future.delayed(const Duration(milliseconds: 150), _scrollToBottom);
  }

  String _formatearHora(int timestamp) {
    if (timestamp == 0) return '';
    final dt = DateTime.fromMillisecondsSinceEpoch(timestamp);
    final hora = dt.hour.toString().padLeft(2, '0');
    final minuto = dt.minute.toString().padLeft(2, '0');
    return '$hora:$minuto';
  }

  @override
  Widget build(BuildContext context) {
    final mensajesAsync = ref.watch(mensajesProvider);

    return Scaffold(
      appBar: AppBar(
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: const [
            Icon(Icons.sports_esports, color: AppTheme.neonCyan, size: 28),
            SizedBox(width: 10),
            Text(
              'GAMER CHAT ROOM',
              style: TextStyle(
                fontWeight: FontWeight.w900,
                letterSpacing: 2.0,
                color: Colors.white,
                shadows: [
                  Shadow(color: AppTheme.neonCyan, blurRadius: 12),
                ],
              ),
            ),
          ],
        ),
        actions: [
          // Indicador de Servidor Online
          Container(
            margin: const EdgeInsets.only(right: 16),
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: AppTheme.cardBg,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: AppTheme.neonGreen.withValues(alpha: 0.6)),
              boxShadow: AppTheme.neonGlow(AppTheme.neonGreen, blur: 6),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: const [
                CircleAvatar(
                  radius: 4,
                  backgroundColor: AppTheme.neonGreen,
                ),
                SizedBox(width: 6),
                Text(
                  'ONLINE',
                  style: TextStyle(
                    color: AppTheme.neonGreen,
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.0,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          // Selector rápido de Nickname Gamer
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            color: AppTheme.surface,
            child: Row(
              children: [
                const Icon(Icons.account_circle, color: AppTheme.neonPurple, size: 20),
                const SizedBox(width: 8),
                const Text(
                  'Jugador:',
                  style: TextStyle(color: AppTheme.textSecondary, fontWeight: FontWeight.bold),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: ['Erick', 'Danna', 'Player1', 'Player2'].map((nick) {
                        final seleccionado = _usuario == nick;
                        return Padding(
                          padding: const EdgeInsets.only(right: 8.0),
                          child: ChoiceChip(
                            label: Text(
                              nick,
                              style: TextStyle(
                                color: seleccionado ? Colors.black : Colors.white,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            selected: seleccionado,
                            selectedColor: AppTheme.neonCyan,
                            backgroundColor: AppTheme.cardBg,
                            onSelected: (val) {
                              if (val) setState(() => _usuario = nick);
                            },
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Lista de Mensajes
          Expanded(
            child: mensajesAsync.when(
              data: (mensajes) {
                if (mensajes.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: const [
                        Icon(Icons.headset_mic, size: 64, color: AppTheme.textSecondary),
                        SizedBox(height: 12),
                        Text(
                          'SALA VACÍA',
                          style: TextStyle(
                            color: AppTheme.neonCyan,
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 1.5,
                          ),
                        ),
                        SizedBox(height: 6),
                        Text(
                          'Transmite el primer mensaje del lobby...',
                          style: TextStyle(color: AppTheme.textSecondary, fontSize: 13),
                        ),
                      ],
                    ),
                  );
                }

                WidgetsBinding.instance.addPostFrameCallback((_) => _scrollToBottom());

                return ListView.builder(
                  controller: _scrollController,
                  padding: const EdgeInsets.symmetric(horizontal: 14.0, vertical: 12.0),
                  itemCount: mensajes.length,
                  itemBuilder: (context, index) {
                    final mensaje = mensajes[index];
                    final esMio = mensaje.autor == _usuario;
                    final colorBorder = esMio ? AppTheme.neonCyan : AppTheme.neonPurple;

                    return Align(
                      alignment: esMio ? Alignment.centerRight : Alignment.centerLeft,
                      child: Container(
                        constraints: BoxConstraints(
                          maxWidth: MediaQuery.of(context).size.width * 0.78,
                        ),
                        margin: const EdgeInsets.symmetric(vertical: 6.0),
                        padding: const EdgeInsets.all(12.0),
                        decoration: BoxDecoration(
                          color: esMio ? const Color(0xFF132A38) : AppTheme.cardBg,
                          borderRadius: BorderRadius.only(
                            topLeft: const Radius.circular(16),
                            topRight: const Radius.circular(16),
                            bottomLeft: Radius.circular(esMio ? 16 : 4),
                            bottomRight: Radius.circular(esMio ? 4 : 16),
                          ),
                          border: Border.all(
                            color: colorBorder.withValues(alpha: 0.8),
                            width: 1.2,
                          ),
                          boxShadow: AppTheme.neonGlow(colorBorder, blur: 8, spread: 0.5),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Encabezado del Mensaje (Autor + Hora)
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Row(
                                  children: [
                                    Icon(
                                      esMio ? Icons.videogame_asset : Icons.gamepad,
                                      size: 14,
                                      color: colorBorder,
                                    ),
                                    const SizedBox(width: 4),
                                    Text(
                                      mensaje.autor,
                                      style: TextStyle(
                                        color: colorBorder,
                                        fontSize: 12,
                                        fontWeight: FontWeight.bold,
                                        letterSpacing: 0.8,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(width: 12),
                                Text(
                                  _formatearHora(mensaje.timestamp),
                                  style: const TextStyle(
                                    color: AppTheme.textSecondary,
                                    fontSize: 10,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 6),
                            // Texto del Mensaje
                            Text(
                              mensaje.texto,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 14.5,
                                height: 1.3,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                );
              },
              loading: () => const Center(
                child: CircularProgressIndicator(
                  color: AppTheme.neonCyan,
                ),
              ),
              error: (error, stackTrace) => Center(
                child: Text(
                  'Error de conexión: $error',
                  style: const TextStyle(color: AppTheme.neonPink),
                ),
              ),
            ),
          ),

          // Caja de entrada de Mensajes estilo Gamer
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 10.0),
            decoration: const BoxDecoration(
              color: AppTheme.surface,
              boxShadow: [
                BoxShadow(
                  color: Colors.black54,
                  blurRadius: 10,
                  offset: Offset(0, -2),
                ),
              ],
            ),
            child: SafeArea(
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _controller,
                      style: const TextStyle(color: Colors.white, fontSize: 14.5),
                      decoration: const InputDecoration(
                        hintText: 'Transmitir mensaje al chat...',
                        prefixIcon: Icon(Icons.chat_bubble_outline, color: AppTheme.neonCyan),
                      ),
                      onSubmitted: (_) => _enviar(),
                    ),
                  ),
                  const SizedBox(width: 10),
                  // Botón Enviar Neón
                  Container(
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: const LinearGradient(
                        colors: [AppTheme.neonPurple, AppTheme.neonCyan],
                      ),
                      boxShadow: AppTheme.neonGlow(AppTheme.neonCyan, blur: 12),
                    ),
                    child: IconButton(
                      icon: const Icon(Icons.send_rounded, color: Colors.black, size: 22),
                      onPressed: _enviar,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
