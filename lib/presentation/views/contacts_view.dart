import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';

import '../providers/chat_provider.dart';
import '../providers/auth_provider.dart';
import '../themes/app_theme.dart';
import 'chat_view.dart';

class ContactsView extends ConsumerStatefulWidget {
  const ContactsView({super.key});

  @override
  ConsumerState<ContactsView> createState() => _ContactsViewState();
}

class _ContactsViewState extends ConsumerState<ContactsView> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _abrirChat(BuildContext context, String currentUid, Map<String, dynamic> contact) {
    final contactUid = contact['uid'] as String?;
    if (contactUid == null) return;

    // Generar un ID único para la sala privada (ordenando los UIDs alfabéticamente)
    final ids = [currentUid, contactUid]..sort();
    final chatId = '${ids[0]}_${ids[1]}';
    
    final contactName = contact['displayName'] ?? contact['email']?.split('@')[0] ?? 'Anónimo';

    ref.read(firebaseServiceProvider).marcarChatComoLeido(currentUid, contactUid);

    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => ChatView(
          chatId: chatId,
          title: 'CHAT CON ${contactName.toString().toUpperCase()}',
          otherUid: contactUid,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final usuariosAsync = ref.watch(usuariosProvider);
    final currentUser = ref.watch(currentUserProvider);

    return Scaffold(
      body: Column(
        children: [
          // Buscador
          Container(
            padding: const EdgeInsets.all(16.0),
            color: AppTheme.surface,
            child: TextField(
              controller: _searchController,
              style: GoogleFonts.inter(color: Colors.white),
              onChanged: (val) {
                setState(() {
                  _searchQuery = val.toLowerCase();
                });
              },
              decoration: InputDecoration(
                hintText: 'Buscar jugador por nombre o correo...',
                hintStyle: GoogleFonts.inter(color: AppTheme.textSecondary),
                prefixIcon: const Icon(Icons.search, color: AppTheme.neonCyan),
                filled: true,
                fillColor: AppTheme.cardBg,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(30),
                  borderSide: BorderSide.none,
                ),
                contentPadding: const EdgeInsets.symmetric(vertical: 0),
              ),
            ),
          ),
          
          // Lista de Contactos
          Expanded(
            child: usuariosAsync.when(
              data: (usuarios) {
                final filtrados = usuarios.where((u) {
                  final uid = u['uid'] as String?;
                  if (uid == null) return false;
                  
                  final email = (u['email'] as String?)?.toLowerCase() ?? '';
                  final name = (u['displayName'] as String?)?.toLowerCase() ?? '';
                  return email.contains(_searchQuery) || name.contains(_searchQuery);
                }).toList();

                // Colocar al usuario actual de primero en la lista (opcional pero buena práctica UX)
                filtrados.sort((a, b) {
                  if (a['uid'] == currentUser?.uid) return -1;
                  if (b['uid'] == currentUser?.uid) return 1;
                  return (a['displayName'] ?? '').toString().compareTo((b['displayName'] ?? '').toString());
                });

                // Obtener los datos del usuario actual para saber quién le ha enviado mensajes
                final myData = usuarios.firstWhere(
                  (u) => u['uid'] == currentUser?.uid, 
                  orElse: () => <String, dynamic>{},
                );
                final unreadMap = myData['unread'] as Map<dynamic, dynamic>? ?? {};

                if (filtrados.isEmpty) {
                  return Center(
                    child: Text(
                      'No se encontraron jugadores',
                      style: GoogleFonts.inter(color: AppTheme.textSecondary),
                    ),
                  );
                }

                return ListView.builder(
                  padding: const EdgeInsets.all(12),
                  itemCount: filtrados.length,
                  itemBuilder: (context, index) {
                    final u = filtrados[index];
                    final esMio = u['uid'] == currentUser?.uid;
                    final baseName = u['displayName'] ?? 'Anónimo';
                    final name = esMio ? '$baseName (Tú)' : baseName;
                    final email = u['email'] ?? '';
                    final presencia = u['presencia'] as Map<dynamic, dynamic>?;
                    final userColor = AppTheme.getColorForUser(name);

                    return Card(
                      color: AppTheme.cardBg,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                        side: BorderSide(color: userColor.withValues(alpha: 0.3)),
                      ),
                      margin: const EdgeInsets.symmetric(vertical: 6),
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor: userColor.withValues(alpha: 0.2),
                          child: Text(
                            name[0].toUpperCase(),
                            style: GoogleFonts.rajdhani(
                              color: userColor,
                              fontWeight: FontWeight.bold,
                              fontSize: 20,
                            ),
                          ),
                        ),
                        title: Row(
                          children: [
                            Text(
                              name,
                              style: GoogleFonts.inter(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(width: 8),
                            if (presencia?['estado'] == 'en_linea')
                              Container(
                                width: 8,
                                height: 8,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: AppTheme.neonGreen,
                                  boxShadow: AppTheme.neonGlow(AppTheme.neonGreen, blur: 4),
                                ),
                              )
                            else
                              Container(
                                width: 8,
                                height: 8,
                                decoration: const BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: Colors.grey,
                                ),
                              ),
                          ],
                        ),
                        subtitle: Text(
                          email,
                          style: GoogleFonts.inter(
                            color: AppTheme.textSecondary,
                            fontSize: 12,
                          ),
                        ),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            if (unreadMap[u['uid']] == true)
                              Container(
                                margin: const EdgeInsets.only(right: 12),
                                width: 12,
                                height: 12,
                                decoration: BoxDecoration(
                                  color: Colors.red,
                                  shape: BoxShape.circle,
                                  boxShadow: AppTheme.neonGlow(Colors.red, blur: 5),
                                ),
                              ),
                            IconButton(
                              icon: Icon(Icons.chat, color: userColor),
                              onPressed: () {
                                if (currentUser != null) {
                                  _abrirChat(context, currentUser.uid, u);
                                }
                              },
                            ),
                          ],
                        ),
                        onTap: () {
                          if (currentUser != null) {
                            _abrirChat(context, currentUser.uid, u);
                          }
                        },
                      ),
                    );
                  },
                );
              },
              loading: () => const Center(
                child: CircularProgressIndicator(color: AppTheme.neonCyan),
              ),
              error: (e, trace) => Center(
                child: Text('Error: $e', style: const TextStyle(color: AppTheme.neonPink)),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
