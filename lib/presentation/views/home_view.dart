import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';

import 'chat_view.dart';
import 'contacts_view.dart';
import '../themes/app_theme.dart';
import '../providers/auth_provider.dart';
import '../providers/chat_provider.dart';

class HomeView extends ConsumerStatefulWidget {
  const HomeView({super.key});

  @override
  ConsumerState<HomeView> createState() => _HomeViewState();
}

class _HomeViewState extends ConsumerState<HomeView> {
  int _currentIndex = 0;

  final List<Widget> _views = const [
    ChatView(chatId: 'general', title: 'GAMER CHAT ROOM', isGlobal: true),
    ContactsView(),
  ];

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(authServiceProvider).currentUser;
    final hasUnread = user != null
        ? ref.watch(unreadProvider(user.uid)).maybeWhen(
              data: (unreads) => unreads.values.any((isUnread) => isUnread),
              orElse: () => false,
            )
        : false;

    return Scaffold(
      appBar: AppBar(
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.sports_esports, color: AppTheme.neonCyan, size: 28),
            const SizedBox(width: 10),
            Text(
              _currentIndex == 0 ? 'GLOBAL LOBBY' : 'CONTACTOS',
              style: GoogleFonts.rajdhani(
                fontWeight: FontWeight.w900,
                letterSpacing: 2.0,
                color: Colors.white,
                shadows: const [
                  Shadow(color: AppTheme.neonCyan, blurRadius: 12),
                ],
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout, color: AppTheme.neonPink),
            tooltip: 'Cerrar Sesión',
            onPressed: () {
              ref.read(authServiceProvider).signOut();
            },
          ),
        ],
      ),
      body: IndexedStack(
        index: _currentIndex,
        children: _views,
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          boxShadow: [
            BoxShadow(
              color: AppTheme.neonCyan.withValues(alpha: 0.1),
              blurRadius: 10,
              offset: const Offset(0, -2),
            ),
          ],
        ),
        child: BottomNavigationBar(
          backgroundColor: AppTheme.surface,
          selectedItemColor: AppTheme.neonCyan,
          unselectedItemColor: AppTheme.textSecondary,
          selectedLabelStyle: GoogleFonts.orbitron(fontWeight: FontWeight.bold, fontSize: 12),
          unselectedLabelStyle: GoogleFonts.inter(fontSize: 12),
          currentIndex: _currentIndex,
          onTap: (index) => setState(() => _currentIndex = index),
          items: [
            const BottomNavigationBarItem(
              icon: Icon(Icons.public),
              activeIcon: Icon(Icons.public, color: AppTheme.neonCyan, shadows: [Shadow(color: AppTheme.neonCyan, blurRadius: 10)]),
              label: 'Chat Global',
            ),
            BottomNavigationBarItem(
              icon: Badge(
                isLabelVisible: hasUnread,
                backgroundColor: Colors.red,
                child: const Icon(Icons.people),
              ),
              activeIcon: Badge(
                isLabelVisible: hasUnread,
                backgroundColor: Colors.red,
                child: const Icon(Icons.people, color: AppTheme.neonCyan, shadows: [Shadow(color: AppTheme.neonCyan, blurRadius: 10)]),
              ),
              label: 'Contactos',
            ),
          ],
        ),
      ),
    );
  }
}
