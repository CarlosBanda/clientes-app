import 'package:flutter/material.dart';

class Promotion {
  final String id;
  final String titulo;
  final String descripcion;
  final String detalle;
  final double descuento;
  final IconData icono;
  final Color color;
  final DateTime vigencia;
  final String? codigo;

  Promotion({
    required this.id,
    required this.titulo,
    required this.descripcion,
    required this.detalle,
    required this.descuento,
    required this.icono,
    required this.color,
    required this.vigencia,
    this.codigo,
  });
}

class PromotionsScreen extends StatelessWidget {
  PromotionsScreen({super.key});

  final List<Promotion> _promotions = [
    Promotion(
      id: '1',
      titulo: '¡Doble de datos!',
      descripcion: 'Obtén el doble de GB en cualquier plan',
      detalle:
          'Recarga cualquier plan y obtén el doble de datos por tiempo limitado. Aplica para planes Estándar, Premium e Ilimitado.',
      descuento: 100,
      icono: Icons.data_usage,
      color: Colors.blue,
      vigencia: DateTime.now().add(const Duration(days: 7)),
      codigo: 'DOBLE2024',
    ),
    Promotion(
      id: '2',
      titulo: '20% OFF en Plan Premium',
      descripcion: 'Descuento exclusivo por tiempo limitado',
      detalle:
          'Aprovecha un 20% de descuento en el Plan Premium con 10GB de datos, 200 SMS y 500 minutos. Oferta válida solo esta semana.',
      descuento: 20,
      icono: Icons.local_offer,
      color: Colors.orange,
      vigencia: DateTime.now().add(const Duration(days: 5)),
      codigo: 'PREM20',
    ),
    Promotion(
      id: '3',
      titulo: 'Refiere y gana',
      descripcion: 'Invita amigos y obtén saldo gratis',
      detalle:
          'Por cada amigo que se registre con tu código, ambos reciben \$50 de saldo. Sin límite de referidos.',
      descuento: 50,
      icono: Icons.people,
      color: Colors.green,
      vigencia: DateTime.now().add(const Duration(days: 30)),
      codigo: 'REF-CARLOS',
    ),
    Promotion(
      id: '4',
      titulo: 'Recarga y gana',
      descripcion: 'Recarga \$200+ y obtén \$30 de regalo',
      detalle:
          'Realiza una recarga de \$200 o más y te regalamos \$30 de saldo adicional. Aplica una vez por usuario.',
      descuento: 30,
      icono: Icons.card_giftcard,
      color: Colors.purple,
      vigencia: DateTime.now().add(const Duration(days: 15)),
    ),
    Promotion(
      id: '5',
      titulo: 'Redes Sociales Gratis',
      descripcion: 'WhatsApp, Facebook y TikTok sin consumir datos',
      detalle:
          'Activa esta promoción y usa WhatsApp, Facebook y TikTok sin gastar tus datos del plan. Válido por 30 días.',
      descuento: 0,
      icono: Icons.chat_bubble,
      color: Colors.teal,
      vigencia: DateTime.now().add(const Duration(days: 20)),
      codigo: 'SOCIAL0',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Promociones'),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Banner principal
            _buildMainBanner(context),
            const SizedBox(height: 24),

            Text(
              'Ofertas disponibles',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 16),

            ..._promotions.map((promo) => _buildPromoCard(context, promo)),
          ],
        ),
      ),
    );
  }

  Widget _buildMainBanner(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Theme.of(context).primaryColor,
            Colors.blue[300]!,
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.local_fire_department,
                  color: Colors.white, size: 28),
              const SizedBox(width: 8),
              const Text(
                '¡Ofertas Exclusivas!',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            'Aprovecha nuestras promociones por tiempo limitado y ahorra en tu próxima recarga.',
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.9),
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPromoCard(BuildContext context, Promotion promo) {
    final diasRestantes = promo.vigencia.difference(DateTime.now()).inDays;

    return Card(
      elevation: 1,
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: InkWell(
        onTap: () => _showPromoDetail(context, promo),
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  color: promo.color.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(promo.icono, color: promo.color, size: 28),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      promo.titulo,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 15,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      promo.descripcion,
                      style: TextStyle(
                        color: Colors.grey[600],
                        fontSize: 13,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        Icon(Icons.timer_outlined,
                            size: 14, color: Colors.grey[400]),
                        const SizedBox(width: 4),
                        Text(
                          'Válido $diasRestantes días más',
                          style: TextStyle(
                            color: Colors.grey[400],
                            fontSize: 11,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right, color: Colors.grey),
            ],
          ),
        ),
      ),
    );
  }

  void _showPromoDetail(BuildContext context, Promotion promo) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => DraggableScrollableSheet(
        initialChildSize: 0.6,
        maxChildSize: 0.85,
        minChildSize: 0.4,
        expand: false,
        builder: (context, scrollController) {
          return SingleChildScrollView(
            controller: scrollController,
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: Colors.grey[300],
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                Container(
                  width: 64,
                  height: 64,
                  decoration: BoxDecoration(
                    color: promo.color.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Icon(promo.icono, color: promo.color, size: 32),
                ),
                const SizedBox(height: 16),
                Text(
                  promo.titulo,
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  promo.detalle,
                  style: TextStyle(
                    color: Colors.grey[600],
                    fontSize: 15,
                    height: 1.5,
                  ),
                ),
                if (promo.codigo != null) ...[
                  const SizedBox(height: 20),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.grey[100],
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                          color: Colors.grey[300]!, style: BorderStyle.solid),
                    ),
                    child: Column(
                      children: [
                        const Text(
                          'Código de promoción:',
                          style: TextStyle(fontSize: 12, color: Colors.grey),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          promo.codigo!,
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 2,
                            color: promo.color,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  height: 54,
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.pop(ctx);
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                              '¡Promoción "${promo.titulo}" aplicada!'),
                          backgroundColor: Colors.green,
                        ),
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: promo.color,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: const Text(
                      'Aplicar Promoción',
                      style: TextStyle(fontSize: 16, color: Colors.white),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
