import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:food_menu/features/auth/presentation/providers/screens/auth_providers.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_animate/flutter_animate.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authNotifierProvider);
    final user = authState.user;

    ref.listen(authNotifierProvider, (prev, next) {
      if (next.isUnauthenticated) {
        Navigator.of(context).pushReplacementNamed('/login');
      }
    });

    return Scaffold(
      backgroundColor: const Color(0xFF0D0D1A),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Welcome back,',
                          style: GoogleFonts.inter(fontSize: 14, color: Colors.white38)),
                      Text(
                        user?.displayName?.split(' ').first ?? 'Friend',
                        style: GoogleFonts.spaceGrotesk(
                          fontSize: 26, fontWeight: FontWeight.w800,
                          color: Colors.white, letterSpacing: -0.5,
                        ),
                      ),
                    ],
                  ),
                  const _LogoutButton(),
                ],
              ).animate().fadeIn().slideY(begin: -0.1),

              const SizedBox(height: 40),

              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      const Color(0xFF6C63FF).withValues(alpha: 0.15),
                      const Color(0xFF4ECDC4).withValues(alpha: 0.08),
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: const Color(0xFF6C63FF).withValues(alpha: 0.25)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 64, height: 64,
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [Color(0xFF6C63FF), Color(0xFF4ECDC4)],
                        ),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Center(
                        child: Text(
                          (user?.displayName?.isNotEmpty == true
                                  ? user!.displayName![0]
                                  : user?.email[0] ?? 'U')
                              .toUpperCase(),
                          style: GoogleFonts.spaceGrotesk(
                            fontSize: 28, fontWeight: FontWeight.w700, color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                    _InfoRow(icon: Icons.person_outline_rounded, label: 'Name', value: user?.displayName ?? '—'),
                    const SizedBox(height: 12),
                    _InfoRow(icon: Icons.email_outlined, label: 'Email', value: user?.email ?? '—'),
                    const SizedBox(height: 12),
                    _InfoRow(icon: Icons.fingerprint_rounded, label: 'User ID', value: user?.id.substring(0, 16) ?? '—', isCode: true),
                    const SizedBox(height: 12),
                    _InfoRow(
                      icon: Icons.calendar_today_outlined,
                      label: 'Member since',
                      value: user?.createdAt != null
                          ? '${user!.createdAt.day}/${user.createdAt.month}/${user.createdAt.year}'
                          : '—',
                    ),
                  ],
                ),
              ).animate().fadeIn(delay: 200.ms).slideY(begin: 0.1),

              const SizedBox(height: 24),

              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                decoration: BoxDecoration(
                  color: const Color(0xFF4ECDC4).withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: const Color(0xFF4ECDC4).withValues(alpha: 0.3)),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 8, height: 8,
                      decoration: const BoxDecoration(color: Color(0xFF4ECDC4), shape: BoxShape.circle),
                    ),
                    const SizedBox(width: 10),
                    Text(
                      'Session active — you are authenticated via Supabase',
                      style: GoogleFonts.inter(fontSize: 13, color: const Color(0xFF4ECDC4), fontWeight: FontWeight.w500),
                    ),
                  ],
                ),
              ).animate().fadeIn(delay: 350.ms),
            ],
          ),
        ),
      ),
    );
  }
}

class _LogoutButton extends ConsumerWidget {
  const _LogoutButton();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isLoading = ref.watch(authNotifierProvider).isLoading;

    return GestureDetector(
      onTap: isLoading
          ? null
          : () async {
              final confirmed = await showDialog<bool>(
                context: context,
                builder: (ctx) => AlertDialog(
                  backgroundColor: const Color(0xFF1A1A2E),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                  title: Text('Sign Out', style: GoogleFonts.spaceGrotesk(color: Colors.white, fontWeight: FontWeight.w700)),
                  content: Text('Are you sure you want to sign out?', style: GoogleFonts.inter(color: Colors.white60)),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(ctx, false),
                      child: Text('Cancel', style: GoogleFonts.inter(color: Colors.white38)),
                    ),
                    TextButton(
                      onPressed: () => Navigator.pop(ctx, true),
                      child: Text('Sign Out', style: GoogleFonts.inter(color: const Color(0xFFFF6B6B), fontWeight: FontWeight.w700)),
                    ),
                  ],
                ),
              );

              if (confirmed == true) {
                await ref.read(authNotifierProvider.notifier).signOut();
              }
            },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          color: const Color(0xFFFF6B6B).withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: const Color(0xFFFF6B6B).withValues(alpha: 0.3)),
        ),
        child: isLoading
            ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(color: Color(0xFFFF6B6B), strokeWidth: 2))
            : Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.logout_rounded, color: Color(0xFFFF6B6B), size: 16),
                  const SizedBox(width: 6),
                  Text('Logout', style: GoogleFonts.inter(fontSize: 13, fontWeight: FontWeight.w600, color: const Color(0xFFFF6B6B))),
                ],
              ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final bool isCode;

  const _InfoRow({required this.icon, required this.label, required this.value, this.isCode = false});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 16, color: Colors.white38),
        const SizedBox(width: 10),
        Text('$label: ', style: GoogleFonts.inter(fontSize: 13, color: Colors.white38)),
        Expanded(
          child: Text(
            value,
            style: isCode
                ? GoogleFonts.jetBrainsMono(fontSize: 13, color: const Color(0xFF4ECDC4))
                : GoogleFonts.inter(fontSize: 13, color: Colors.white70, fontWeight: FontWeight.w500),
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }
}