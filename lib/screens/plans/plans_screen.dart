import 'package:flutter/material.dart';
import '../../models/plan_model.dart';

class PlansScreen extends StatelessWidget {
  PlansScreen({super.key});

  // Planes simulados
  final List<PlanModel> _planes = [
    PlanModel(
      id: '1',
      nombre: 'Plan Básico',
      descripcion: 'Ideal para uso ligero',
      precio: 99.00,
      datosGB: 3,
      sms: 50,
      minutosLlamadas: 100,
      vigenciaDias: 30,
    ),
    PlanModel(
      id: '2',
      nombre: 'Plan Estándar',
      descripcion: 'Para uso diario moderado',
      precio: 199.00,
      datosGB: 5,
      sms: 100,
      minutosLlamadas: 300,
      vigenciaDias: 30,
    ),
    PlanModel(
      id: '3',
      nombre: 'Plan Premium',
      descripcion: 'Conectividad sin límites',
      precio: 349.00,
      datosGB: 10,
      sms: 200,
      minutosLlamadas: 500,
      vigenciaDias: 30,
    ),
    PlanModel(
      id: '4',
      nombre: 'Plan Ilimitado',
      descripcion: 'Todo lo que necesitas sin preocuparte',
      precio: 499.00,
      datosGB: 20,
      sms: 500,
      minutosLlamadas: 1000,
      vigenciaDias: 30,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Planes Disponibles'),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Elige tu plan',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 8),
            Text(
              'Selecciona el plan que mejor se adapte a tus necesidades',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Colors.grey[600],
                  ),
            ),
            const SizedBox(height: 24),
            Expanded(
              child: ListView.separated(
                itemCount: _planes.length,
                separatorBuilder: (context, index) => const SizedBox(height: 16),
                itemBuilder: (context, index) {
                  return _buildPlanCard(context, _planes[index]);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPlanCard(BuildContext context, PlanModel plan) {
    final bool isPopular = plan.id == '2'; // Marcar estándar como popular

    return Card(
      elevation: isPopular ? 4 : 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: isPopular
            ? BorderSide(color: Theme.of(context).primaryColor, width: 2)
            : BorderSide.none,
      ),
      child: InkWell(
        onTap: () {
          Navigator.pushNamed(context, '/payment', arguments: plan);
        },
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        plan.nombre,
                        style:
                            Theme.of(context).textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.bold,
                                ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        plan.descripcion,
                        style: TextStyle(color: Colors.grey[600], fontSize: 13),
                      ),
                    ],
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        '\$${plan.precio.toStringAsFixed(0)}',
                        style:
                            Theme.of(context).textTheme.headlineSmall?.copyWith(
                                  fontWeight: FontWeight.bold,
                                  color: Theme.of(context).primaryColor,
                                ),
                      ),
                      Text(
                        '/mes',
                        style: TextStyle(color: Colors.grey[600], fontSize: 12),
                      ),
                    ],
                  ),
                ],
              ),
              if (isPopular) ...[
                const SizedBox(height: 8),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: Theme.of(context).primaryColor.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    '⭐ Más popular',
                    style: TextStyle(
                      color: Theme.of(context).primaryColor,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
              const SizedBox(height: 16),
              const Divider(),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _buildFeature(
                    icon: Icons.wifi,
                    value: '${plan.datosGB.toStringAsFixed(0)} GB',
                    label: 'Datos',
                  ),
                  _buildFeature(
                    icon: Icons.message_outlined,
                    value: '${plan.sms}',
                    label: 'SMS',
                  ),
                  _buildFeature(
                    icon: Icons.phone_in_talk_outlined,
                    value: '${plan.minutosLlamadas} min',
                    label: 'Llamadas',
                  ),
                ],
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.pushNamed(context, '/payment', arguments: plan);
                  },
                  style: ElevatedButton.styleFrom(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                  child: const Text('Seleccionar Plan'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFeature({
    required IconData icon,
    required String value,
    required String label,
  }) {
    return Column(
      children: [
        Icon(icon, size: 20, color: Colors.grey[600]),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
        ),
        Text(
          label,
          style: TextStyle(color: Colors.grey[600], fontSize: 11),
        ),
      ],
    );
  }
}
