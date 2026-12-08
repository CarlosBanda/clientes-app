import 'package:flutter/material.dart';
import 'package:percent_indicator/percent_indicator.dart';
import 'package:provider/provider.dart';
import '../../providers/consumo_provider.dart';
import '../../providers/auth_provider.dart';
import '../../widgets/skeleton_loader.dart';
import '../wallet/wallet_screen.dart';

class _QuickAction {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _QuickAction({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, this.onSelectTab});

  /// Cambia la pestaña del navbar (la provee MainShell).
  final ValueChanged<int>? onSelectTab;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  void initState() {
    super.initState();
    // Cargar consumo al iniciar
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ConsumoProvider>().fetchConsumo();
    });
  }

  @override
  Widget build(BuildContext context) {
    final consumoProvider = context.watch<ConsumoProvider>();
    final authProvider = context.watch<AuthProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Mi Consumo'),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.account_balance_wallet_outlined),
            onPressed: () => Navigator.pushNamed(context, '/wallet'),
          ),
          IconButton(
            icon: const Icon(Icons.notifications_outlined),
            onPressed: () {},
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () => consumoProvider.refresh(),
        child: consumoProvider.isLoading && consumoProvider.consumo == null
            ? const SingleChildScrollView(
                physics: AlwaysScrollableScrollPhysics(),
                child: HomeSkeletonLoader(),
              )
            : SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Saludo y plan actual
                    _buildHeader(context, authProvider),
                    const SizedBox(height: 20),

                    // Accesos rápidos
                    _buildQuickActions(context),
                    const SizedBox(height: 24),

                    if (consumoProvider.consumo != null) ...[
                      // Consumo de datos
                      _buildConsumoCard(
                        context,
                        titulo: 'Datos Móviles',
                        icono: Icons.wifi,
                        color: Colors.blue,
                        usado:
                            '${consumoProvider.consumo!.datosUsadosGB.toStringAsFixed(1)} GB',
                        total:
                            '${consumoProvider.consumo!.datosTotalGB.toStringAsFixed(1)} GB',
                        porcentaje: consumoProvider.consumo!.porcentajeDatos,
                      ),
                      const SizedBox(height: 16),

                      // Consumo de SMS
                      _buildConsumoCard(
                        context,
                        titulo: 'SMS',
                        icono: Icons.message_outlined,
                        color: Colors.green,
                        usado: '${consumoProvider.consumo!.smsUsados}',
                        total: '${consumoProvider.consumo!.smsTotal}',
                        porcentaje: consumoProvider.consumo!.porcentajeSms,
                      ),
                      const SizedBox(height: 16),

                      // Consumo de llamadas
                      _buildConsumoCard(
                        context,
                        titulo: 'Llamadas',
                        icono: Icons.phone_in_talk_outlined,
                        color: Colors.orange,
                        usado: '${consumoProvider.consumo!.minutosUsados} min',
                        total: '${consumoProvider.consumo!.minutosTotal} min',
                        porcentaje:
                            consumoProvider.consumo!.porcentajeMinutos,
                      ),
                      const SizedBox(height: 24),

                      // Fecha de renovación
                      _buildRenovacionCard(context, consumoProvider),
                    ],
                  ],
                ),
              ),
      ),
    );
  }

  Widget _buildQuickActions(BuildContext context) {
    final actions = <_QuickAction>[
      _QuickAction(
        icon: Icons.add_card,
        label: 'Recarga',
        color: Colors.green,
        onTap: () => WalletScreen.showRecargarDialog(context),
      ),
      _QuickAction(
        icon: Icons.shopping_cart_outlined,
        label: 'Planes',
        color: Colors.blue,
        onTap: () => widget.onSelectTab != null
            ? widget.onSelectTab!(1)
            : Navigator.pushNamed(context, '/plans'),
      ),
      _QuickAction(
        icon: Icons.account_balance_wallet_outlined,
        label: 'Wallet',
        color: Colors.purple,
        onTap: () => Navigator.pushNamed(context, '/wallet'),
      ),
      _QuickAction(
        icon: Icons.receipt_long_outlined,
        label: 'Historial',
        color: Colors.orange,
        onTap: () => Navigator.pushNamed(context, '/history'),
      ),
    ];

    return Row(
      children: actions
          .map((a) => Expanded(child: _buildQuickActionButton(context, a)))
          .toList(),
    );
  }

  Widget _buildQuickActionButton(BuildContext context, _QuickAction action) {
    return InkWell(
      onTap: action.onTap,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                color: action.color.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Icon(action.icon, color: action.color, size: 28),
            ),
            const SizedBox(height: 6),
            Text(
              action.label,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context, AuthProvider authProvider) {
    final nombre = authProvider.user?.nombre ?? 'Usuario';

    return Card(
      elevation: 0,
      color: Theme.of(context).primaryColor.withValues(alpha: 0.1),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Row(
          children: [
            CircleAvatar(
              radius: 28,
              backgroundColor: Theme.of(context).primaryColor,
              child: const Icon(Icons.person, color: Colors.white, size: 28),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '¡Hola, $nombre!',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    authProvider.user?.planActual ?? 'Sin plan activo',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: Colors.grey[600],
                        ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildConsumoCard(
    BuildContext context, {
    required String titulo,
    required IconData icono,
    required Color color,
    required String usado,
    required String total,
    required double porcentaje,
  }) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(icono, color: color, size: 24),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        titulo,
                        style:
                            Theme.of(context).textTheme.titleSmall?.copyWith(
                                  fontWeight: FontWeight.bold,
                                ),
                      ),
                      Text(
                        '$usado de $total',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: Colors.grey[600],
                            ),
                      ),
                    ],
                  ),
                ),
                Text(
                  '${(porcentaje * 100).toStringAsFixed(0)}%',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: color,
                      ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            LinearPercentIndicator(
              lineHeight: 10,
              percent: porcentaje.clamp(0.0, 1.0),
              backgroundColor: Colors.grey[200],
              progressColor: color,
              barRadius: const Radius.circular(5),
              padding: EdgeInsets.zero,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRenovacionCard(
      BuildContext context, ConsumoProvider consumoProvider) {
    final diasRestantes = consumoProvider.consumo!.fechaRenovacion
        .difference(DateTime.now())
        .inDays;

    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: Colors.purple.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(Icons.calendar_today,
                  color: Colors.purple, size: 24),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Renovación',
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                  Text(
                    'Faltan $diasRestantes días',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Colors.grey[600],
                        ),
                  ),
                ],
              ),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pushNamed(context, '/plans');
              },
              style: ElevatedButton.styleFrom(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              child: const Text('Recargar'),
            ),
          ],
        ),
      ),
    );
  }
}
