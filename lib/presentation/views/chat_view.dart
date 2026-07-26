import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/chat_provider.dart';
import '../providers/auth_provider.dart';
import '../themes/app_theme.dart';
import '../../domain/models/mensaje.dart';
import 'package:google_fonts/google_fonts.dart';

class ChatView extends ConsumerStatefulWidget {
  final String chatId;
  final String title;
  final String? otherUid;
  final bool isGlobal;

  const ChatView({
    super.key,
    required this.chatId,
    required this.title,
    this.otherUid,
    this.isGlobal = false,
  });

  @override
  ConsumerState<ChatView> createState() => _ChatViewState();
}

class _ChatViewState extends ConsumerState<ChatView> {
  late final TextEditingController _controller;
  final ScrollController _scrollController = ScrollController();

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

  void _enviar(String nombreUsuario, String? currentUid) {
    final texto = _controller.text.trim();

    if (texto.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            '⚠️ Escribe algo antes de transmitir el mensaje',
            style: GoogleFonts.inter(fontWeight: FontWeight.bold, color: Colors.white),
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
        autor: nombreUsuario,
        timestamp: DateTime.now().millisecondsSinceEpoch,
      ),
      chatId: widget.chatId,
      currentUid: currentUid,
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

  String _formatearFecha(int timestamp) {
    final dt = DateTime.fromMillisecondsSinceEpoch(timestamp);
    final now = DateTime.now();
    if (dt.year == now.year && dt.month == now.month && dt.day == now.day) return "HOY";
    final ayer = now.subtract(const Duration(days: 1));
    if (dt.year == ayer.year && dt.month == ayer.month && dt.day == ayer.day) return "AYER";
    
    final meses = ['Ene', 'Feb', 'Mar', 'Abr', 'May', 'Jun', 'Jul', 'Ago', 'Sep', 'Oct', 'Nov', 'Dic'];
    return "${dt.day} ${meses[dt.month - 1]} ${dt.year}".toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    final mensajesAsync = ref.watch(mensajesProvider(widget.chatId));
    final user = ref.watch(currentUserProvider);
    final nombreUsuario = user?.displayName ?? user?.email?.split('@')[0] ?? 'Anónimo';

    // Marcar como leído si es un chat privado y sabemos quién es el otro
    if (user != null && widget.otherUid != null) {
      ref.read(firebaseServiceProvider).marcarChatComoLeido(user.uid, widget.otherUid!);
    }

    return Scaffold(
      appBar: widget.isGlobal
          ? null
          : AppBar(
              title: Row(
                children: [
                  const Icon(Icons.sports_esports, color: AppTheme.neonCyan, size: 28),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      widget.title,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.rajdhani(
                        fontWeight: FontWeight.w900,
                        letterSpacing: 2.0,
                        color: Colors.white,
                        shadows: [
                          const Shadow(color: AppTheme.neonCyan, blurRadius: 12),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
        actions: [
          IconButton(
            icon: const Icon(Icons.arrow_back, color: AppTheme.neonCyan),
            tooltip: 'Volver',
            onPressed: () {
              Navigator.of(context).pop();
            },
          ),
        ],
      ),
      body: Column(
        children: [
          // Lista de Mensajes
          Expanded(
            child: mensajesAsync.when(
              data: (mensajes) {
                if (mensajes.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.headset_mic, size: 64, color: AppTheme.textSecondary),
                        const SizedBox(height: 12),
                        Text(
                          'SALA VACÍA',
                          style: GoogleFonts.rajdhani(
                            color: AppTheme.neonCyan,
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 1.5,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'Transmite el primer mensaje del lobby...',
                          style: GoogleFonts.inter(color: AppTheme.textSecondary, fontSize: 13),
                        ),
                      ],
                    ),
                  );
                }

                WidgetsBinding.instance.addPostFrameCallback((_) => _scrollToBottom());

                List<dynamic> items = [];
                String? ultimaFecha;
                for (final m in mensajes) {
                  final fechaStr = _formatearFecha(m.timestamp);
                  if (fechaStr != ultimaFecha) {
                    items.add(fechaStr);
                    ultimaFecha = fechaStr;
                  }
                  items.add(m);
                }

                return ListView.builder(
                  controller: _scrollController,
                  padding: const EdgeInsets.symmetric(horizontal: 14.0, vertical: 12.0),
                  itemCount: items.length,
                  itemBuilder: (context, index) {
                    final item = items[index];

                    if (item is String) {
                      return Padding(
                        padding: const EdgeInsets.symmetric(vertical: 16.0),
                        child: Center(
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 4.0),
                            decoration: BoxDecoration(
                              color: AppTheme.surface.withValues(alpha: 0.8),
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(color: AppTheme.textSecondary.withValues(alpha: 0.3)),
                            ),
                            child: Text(
                              item,
                              style: GoogleFonts.orbitron(
                                color: AppTheme.textSecondary,
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                                letterSpacing: 1.5,
                              ),
                            ),
                          ),
                        ),
                      );
                    }

                    final mensaje = item as Mensaje;
                    final esMio = mensaje.autor == nombreUsuario;
                    final colorBorder = esMio ? AppTheme.neonCyan : AppTheme.getColorForUser(mensaje.autor);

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
                                      style: GoogleFonts.inter(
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
                                  style: GoogleFonts.inter(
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
                              style: GoogleFonts.inter(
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
                      style: GoogleFonts.inter(color: Colors.white, fontSize: 14.5),
                      decoration: const InputDecoration(
                        hintText: 'Transmitir mensaje al chat...',
                        prefixIcon: Icon(Icons.chat_bubble_outline, color: AppTheme.neonCyan),
                      ),
                      onSubmitted: (_) => _enviar(nombreUsuario, user?.uid),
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
                      onPressed: () => _enviar(nombreUsuario, user?.uid),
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
