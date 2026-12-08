import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/theme_provider.dart';
import '../../providers/auth_provider.dart';
import '../../services/biometric_service.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final themeProvider = context.watch<ThemeProvider>();
    final authProvider = context.watch<AuthProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Ajustes'),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Sección de Ajustes
            _buildSectionTitle(context, 'Configuración'),
            const SizedBox(height: 12),
            _buildSwitchTile(
              context,
              icon: Icons.dark_mode_outlined,
              title: 'Modo Oscuro',
              subtitle: themeProvider.isDark ? 'Activado' : 'Desactivado',
              value: themeProvider.isDark,
              onChanged: (value) => themeProvider.toggleTheme(),
            ),
            _buildSwitchTile(
              context,
              icon: Icons.fingerprint,
              title: 'Autenticación Biométrica',
              subtitle: authProvider.biometricEnabled
                  ? 'Activada'
                  : 'Desactivada',
              value: authProvider.biometricEnabled,
              onChanged: (value) async {
                if (value) {
                  final biometric = BiometricService();
                  final available = await biometric.isAvailable();
                  if (available) {
                    final success = await biometric.authenticate();
                    if (success) {
                      authProvider.setBiometric(true);
                    }
                  } else {
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text(
                              'Biométricos no disponibles en este dispositivo'),
                        ),
                      );
                    }
                  }
                } else {
                  authProvider.setBiometric(false);
                }
              },
            ),
            _buildSettingsTile(
              context,
              icon: Icons.pin_outlined,
              title: 'PIN de Seguridad',
              subtitle: authProvider.hasPin
                  ? 'Configurado'
                  : 'No configurado',
              onTap: () {
                Navigator.pushNamed(context, '/set-pin');
              },
            ),
            _buildSettingsTile(
              context,
              icon: Icons.notifications_outlined,
              title: 'Notificaciones',
              subtitle: 'Configurar alertas y avisos',
              onTap: () {},
            ),
            _buildSettingsTile(
              context,
              icon: Icons.language,
              title: 'Idioma',
              subtitle: 'Español',
              onTap: () {},
            ),
            _buildSettingsTile(
              context,
              icon: Icons.security_outlined,
              title: 'Privacidad y Seguridad',
              subtitle: 'Gestionar permisos y datos',
              onTap: () {},
            ),
            const SizedBox(height: 32),

            // Sección de Preguntas Frecuentes
            _buildSectionTitle(context, 'Preguntas Frecuentes'),
            const SizedBox(height: 12),
            _buildFaqItem(
              context,
              question: '¿Cómo puedo recargar mi plan?',
              answer:
                  'Puedes recargar tu plan desde la sección "Planes" en el menú principal. Selecciona el plan que deseas y elige tu método de pago preferido: tarjeta de débito/crédito, pago por referencia en tienda, o usando tu saldo de wallet.',
            ),
            _buildFaqItem(
              context,
              question: '¿Qué pasa si se terminan mis datos?',
              answer:
                  'Cuando tus datos se agoten, tu velocidad de navegación se reducirá. Puedes comprar un paquete adicional o esperar a tu fecha de renovación para recuperar tu velocidad completa.',
            ),
            _buildFaqItem(
              context,
              question: '¿Cómo pago con referencia?',
              answer:
                  'Al seleccionar "Pago por referencia", se te generará un número de referencia único. Presenta este número en cualquier tienda de conveniencia (OXXO, 7-Eleven) o banco para realizar el pago. Tu plan se activará en un máximo de 24 horas.',
            ),
            _buildFaqItem(
              context,
              question: '¿Puedo cambiar de plan en cualquier momento?',
              answer:
                  'Sí, puedes cambiar de plan en cualquier momento. El nuevo plan se activará inmediatamente si pagas con tarjeta o wallet, o al confirmar el pago por referencia.',
            ),
            _buildFaqItem(
              context,
              question: '¿Cómo funciona el wallet?',
              answer:
                  'El wallet es tu saldo prepago dentro de la app. Puedes recargarlo con tarjeta o en tienda y usarlo para pagar planes de forma instantánea sin ingresar datos de tarjeta cada vez.',
            ),
            _buildFaqItem(
              context,
              question: '¿Cómo contacto a soporte?',
              answer:
                  'Puedes contactarnos a través del chat en la app, llamando al *611 desde tu línea OMV, o enviando un correo a soporte@omv.com. Nuestro horario de atención es de lunes a domingo, 8:00 AM a 10:00 PM.',
            ),
            const SizedBox(height: 32),

            // Sección de Soporte
            _buildSectionTitle(context, 'Soporte'),
            const SizedBox(height: 12),
            _buildSettingsTile(
              context,
              icon: Icons.chat_outlined,
              title: 'Chat de soporte',
              subtitle: 'Habla con un asesor',
              onTap: () {},
            ),
            _buildSettingsTile(
              context,
              icon: Icons.phone_outlined,
              title: 'Llamar a soporte',
              subtitle: '*611 (sin costo)',
              onTap: () {},
            ),
            _buildSettingsTile(
              context,
              icon: Icons.email_outlined,
              title: 'Correo electrónico',
              subtitle: 'soporte@omv.com',
              onTap: () {},
            ),
            const SizedBox(height: 32),

            // Acerca de
            _buildSectionTitle(context, 'Acerca de'),
            const SizedBox(height: 12),
            _buildSettingsTile(
              context,
              icon: Icons.local_offer_outlined,
              title: 'Promociones',
              subtitle: 'Ver ofertas disponibles',
              onTap: () => Navigator.pushNamed(context, '/promotions'),
            ),
            _buildSettingsTile(
              context,
              icon: Icons.info_outlined,
              title: 'Versión de la app',
              subtitle: '1.0.0',
              onTap: () {},
            ),
            _buildSettingsTile(
              context,
              icon: Icons.description_outlined,
              title: 'Términos y condiciones',
              subtitle: 'Leer términos del servicio',
              onTap: () {},
            ),
            _buildSettingsTile(
              context,
              icon: Icons.privacy_tip_outlined,
              title: 'Aviso de privacidad',
              subtitle: 'Política de privacidad',
              onTap: () {},
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionTitle(BuildContext context, String title) {
    return Text(
      title,
      style: Theme.of(context).textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.bold,
          ),
    );
  }

  Widget _buildSettingsTile(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return Card(
      elevation: 0,
      color: Theme.of(context).brightness == Brightness.dark
          ? Colors.grey[850]
          : Colors.grey[50],
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: Icon(icon, color: Theme.of(context).primaryColor),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.w500)),
        subtitle: Text(
          subtitle,
          style: TextStyle(color: Colors.grey[600], fontSize: 12),
        ),
        trailing: const Icon(Icons.chevron_right, size: 20),
        onTap: onTap,
      ),
    );
  }

  Widget _buildSwitchTile(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String subtitle,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    return Card(
      elevation: 0,
      color: Theme.of(context).brightness == Brightness.dark
          ? Colors.grey[850]
          : Colors.grey[50],
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      margin: const EdgeInsets.only(bottom: 8),
      child: SwitchListTile(
        secondary: Icon(icon, color: Theme.of(context).primaryColor),
        title:
            Text(title, style: const TextStyle(fontWeight: FontWeight.w500)),
        subtitle: Text(
          subtitle,
          style: TextStyle(color: Colors.grey[600], fontSize: 12),
        ),
        value: value,
        onChanged: onChanged,
      ),
    );
  }

  Widget _buildFaqItem(
    BuildContext context, {
    required String question,
    required String answer,
  }) {
    return Card(
      elevation: 0,
      color: Theme.of(context).brightness == Brightness.dark
          ? Colors.grey[850]
          : Colors.grey[50],
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      margin: const EdgeInsets.only(bottom: 8),
      child: ExpansionTile(
        tilePadding: const EdgeInsets.symmetric(horizontal: 16),
        childrenPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        leading:
            Icon(Icons.help_outline, color: Theme.of(context).primaryColor),
        title: Text(
          question,
          style: const TextStyle(fontWeight: FontWeight.w500, fontSize: 14),
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        children: [
          Text(
            answer,
            style: TextStyle(color: Colors.grey[700], fontSize: 14),
          ),
          const SizedBox(height: 8),
        ],
      ),
    );
  }
}
