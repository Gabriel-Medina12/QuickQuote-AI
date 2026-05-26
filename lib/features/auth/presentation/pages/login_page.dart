import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:quick_quote_ai/features/onboarding/presentation/pages/onboarding_page.dart';
import 'package:quick_quote_ai/features/dashboard/presentation/pages/dashboard_page.dart';

class LoginPage extends StatelessWidget {
  const LoginPage({super.key});

  Future<void> _handleGoogleLogin(BuildContext context) async {
    try {
      // Configurar Google Sign In para Web con tu ID Real
      final GoogleSignIn googleSignIn = GoogleSignIn(
        clientId: '504830347253-a5siidir4apdkjc6qtcnil2c96c14g4f.apps.googleusercontent.com',
      );

      final GoogleSignInAccount? googleUser = await googleSignIn.signIn();
      if (googleUser == null) return; // Usuario canceló

      final GoogleSignInAuthentication googleAuth = await googleUser.authentication;
      final AuthCredential credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      await FirebaseAuth.instance.signInWithCredential(credential);
      
      if (context.mounted) {
        // Verificar si ya completó el onboarding
        final user = FirebaseAuth.instance.currentUser;
        final doc = await FirebaseFirestore.instance.collection('users').doc(user?.uid).get();
        
        if (context.mounted) {
          if (doc.exists && (doc.data()?['onboardingCompleted'] ?? false)) {
            Navigator.of(context).pushReplacement(
              MaterialPageRoute(builder: (_) => DashboardPage()),
            );
          } else {
            Navigator.of(context).pushReplacement(
              MaterialPageRoute(builder: (_) => OnboardingPage()),
            );
          }
        }
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error con Google: $e')),
        );
      }
    }
  }

  Future<void> _handleAnonymousLogin(BuildContext context) async {
    try {
      await FirebaseAuth.instance.signInAnonymously();
      if (context.mounted) {
        // Verificar si ya completó el onboarding
        final user = FirebaseAuth.instance.currentUser;
        final doc = await FirebaseFirestore.instance.collection('users').doc(user?.uid).get();
        
        if (context.mounted) {
          if (doc.exists && (doc.data()?['onboardingCompleted'] ?? false)) {
            Navigator.of(context).pushReplacement(
              MaterialPageRoute(builder: (_) => DashboardPage()),
            );
          } else {
            Navigator.of(context).pushReplacement(
              MaterialPageRoute(builder: (_) => OnboardingPage()),
            );
          }
        }
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 40),
              Container(
                width: 60,
                height: 60,
                alignment: Alignment.centerLeft,
                child: Container(
                  decoration: BoxDecoration(
                    color: theme.primaryColor,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  width: 60,
                  height: 60,
                  child: const Icon(Icons.bolt, color: Colors.white, size: 36),
                ),
              ),
              const SizedBox(height: 32),
              Text(
                'Bienvenido a\nQuickQuote AI',
                style: theme.textTheme.displaySmall?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: theme.primaryColor,
                  height: 1.2,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                'Inicia sesión para empezar a cotizar en minutos, no en horas.',
                style: theme.textTheme.bodyLarge,
              ),
              const Spacer(),
              _buildLoginButton(
                context,
                icon: Icons.g_mobiledata,
                label: 'Continuar con Google',
                onPressed: () => _handleGoogleLogin(context),
              ),
              const SizedBox(height: 16),
              _buildLoginButton(
                context,
                icon: Icons.email_outlined,
                label: 'Continuar con Email',
                isOutline: true,
                onPressed: () => _handleAnonymousLogin(context),
              ),
              const SizedBox(height: 32),
              Center(
                child: Text(
                  'Al continuar, aceptas nuestros Términos y Condiciones',
                  style: theme.textTheme.bodySmall,
                  textAlign: TextAlign.center,
                ),
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLoginButton(
    BuildContext context, {
    required IconData icon,
    required String label,
    required VoidCallback onPressed,
    bool isOutline = false,
  }) {
    final theme = Theme.of(context);
    
    if (isOutline) {
      return OutlinedButton.icon(
        onPressed: onPressed,
        icon: Icon(icon, size: 24, color: theme.primaryColor),
        label: Text(
          label,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: theme.primaryColor,
          ),
        ),
        style: OutlinedButton.styleFrom(
          padding: const EdgeInsets.symmetric(vertical: 16),
          side: BorderSide(color: theme.primaryColor.withOpacity(0.2)),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      );
    }
    
    return ElevatedButton.icon(
      onPressed: onPressed,
      icon: Icon(icon, size: 24, color: Colors.white),
      label: Text(
        label,
        style: const TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
