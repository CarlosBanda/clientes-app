import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../providers/wallet_provider.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final currencyFormat = NumberFormat.currency(locale: 'es_MX', symbol: '\$');
  final dateFormat = DateFormat('dd MMM yyyy, HH:mm', 'es');

  final TextEditingController _searchController = TextEditingController();

  // Estado de filtros
  String _searchQuery = '';
  EstadoTransaccion? _estadoFiltro;
  DateTimeRange? _rangoFechas;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _searchController.addListener(() {
      setState(() => _searchQuery = _searchController.text.trim().toLowerCase());
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  bool get _hasActiveFilters =>
      _estadoFiltro != null || _rangoFechas != null;

  int get _activeFilterCount =>
      (_estadoFiltro != null ? 1 : 0) + (_rangoFechas != null ? 1 : 0);

  /// Aplica tab (tipo) + búsqueda + estado + rango de fechas.
  List<Transaction> _applyFilters(
    List<Transaction> source, {
    TipoTransaccion? tipo,
  }) {
    return source.where((t) {
      // Filtro por tipo (tab)
      if (tipo != null && t.tipo != tipo) return false;

      // Filtro por búsqueda de texto en la descripción
      if (_searchQuery.isNotEmpty &&
          !t.descripcion.toLowerCase().contains(_searchQuery)) {
        return false;
      }

      // Filtro por estado
      if (_estadoFiltro != null && t.estado != _estadoFiltro) return false;

      // Filtro por rango de fechas (inclusivo)
      if (_rangoFechas != null) {
        final fecha = DateTime(t.fecha.year, t.fecha.month, t.fecha.day);
        final inicio = DateTime(_rangoFechas!.start.year,
            _rangoFechas!.start.month, _rangoFechas!.start.day);
        final fin = DateTime(_rangoFechas!.end.year, _rangoFechas!.end.month,
            _rangoFechas!.end.day);
        if (fecha.isBefore(inicio) || fecha.isAfter(fin)) return false;
      }

      return true;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final wallet = context.watch<WalletProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Historial'),
        centerTitle: true,
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(text: 'Todos'),
            Tab(text: 'Recargas'),
            Tab(text: 'Pagos'),
          ],
        ),
      ),
      body: Column(
        children: [
          _buildSearchAndFilterBar(),
          if (_hasActiveFilters) _buildActiveFiltersRow(),
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                _buildTransactionList(
                  _applyFilters(wallet.transacciones),
                ),
                _buildTransactionList(
                  _applyFilters(wallet.transacciones,
                      tipo: TipoTransaccion.recarga),
                ),
                _buildTransactionList(
                  _applyFilters(wallet.transacciones,
                      tipo: TipoTransaccion.pago),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchAndFilterBar() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: _searchController,
              textInputAction: TextInputAction.search,
              decoration: InputDecoration(
                hintText: 'Buscar por descripción...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _searchQuery.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear),
                        tooltip: 'Limpiar búsqueda',
                        onPressed: () => _searchController.clear(),
                      )
                    : null,
                isDense: true,
                contentPadding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: Colors.grey[300]!),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: Colors.grey[300]!),
                ),
              ),
            ),
          ),
          const SizedBox(width: 8),
          // Botón de filtros con badge de conteo
          Stack(
            clipBehavior: Clip.none,
            children: [
              Material(
                color: _hasActiveFilters
                    ? Theme.of(context).primaryColor
                    : (Theme.of(context).brightness == Brightness.dark
                        ? Colors.grey[850]
                        : Colors.grey[100]),
                borderRadius: BorderRadius.circular(12),
                child: InkWell(
                  borderRadius: BorderRadius.circular(12),
                  onTap: _openFilterSheet,
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Icon(
                      Icons.tune,
                      color: _hasActiveFilters
                          ? Colors.white
                          : Theme.of(context).iconTheme.color,
                    ),
                  ),
                ),
              ),
              if (_activeFilterCount > 0)
                Positioned(
                  right: -2,
                  top: -2,
                  child: Container(
                    padding: const EdgeInsets.all(5),
                    decoration: const BoxDecoration(
                      color: Colors.red,
                      shape: BoxShape.circle,
                    ),
                    constraints:
                        const BoxConstraints(minWidth: 18, minHeight: 18),
                    child: Text(
                      '$_activeFilterCount',
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildActiveFiltersRow() {
    final dateChipFormat = DateFormat('dd MMM', 'es');
    return SizedBox(
      height: 44,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        children: [
          if (_estadoFiltro != null)
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: Chip(
                label: Text('Estado: ${_estadoLabel(_estadoFiltro!)}'),
                onDeleted: () => setState(() => _estadoFiltro = null),
                deleteIcon: const Icon(Icons.close, size: 16),
              ),
            ),
          if (_rangoFechas != null)
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: Chip(
                label: Text(
                  '${dateChipFormat.format(_rangoFechas!.start)} - '
                  '${dateChipFormat.format(_rangoFechas!.end)}',
                ),
                onDeleted: () => setState(() => _rangoFechas = null),
                deleteIcon: const Icon(Icons.close, size: 16),
              ),
            ),
          if (_hasActiveFilters)
            TextButton.icon(
              onPressed: () => setState(() {
                _estadoFiltro = null;
                _rangoFechas = null;
              }),
              icon: const Icon(Icons.clear_all, size: 18),
              label: const Text('Limpiar'),
            ),
        ],
      ),
    );
  }

  void _openFilterSheet() {
    // Estado temporal dentro del sheet
    EstadoTransaccion? tempEstado = _estadoFiltro;
    DateTimeRange? tempRango = _rangoFechas;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setSheetState) {
            final dateLabelFormat = DateFormat('dd MMM yyyy', 'es');
            return Padding(
              padding: EdgeInsets.only(
                left: 20,
                right: 20,
                top: 20,
                bottom: 20 + MediaQuery.of(ctx).viewInsets.bottom,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 40,
                      height: 4,
                      margin: const EdgeInsets.only(bottom: 16),
                      decoration: BoxDecoration(
                        color: Colors.grey[300],
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                  Text(
                    'Filtrar transacciones',
                    style: Theme.of(ctx).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                  const SizedBox(height: 20),

                  // Estado
                  Text(
                    'Estado',
                    style: Theme.of(ctx).textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    children: EstadoTransaccion.values.map((estado) {
                      final selected = tempEstado == estado;
                      return ChoiceChip(
                        label: Text(_estadoLabel(estado)),
                        selected: selected,
                        onSelected: (_) {
                          setSheetState(() {
                            tempEstado = selected ? null : estado;
                          });
                        },
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 20),

                  // Rango de fechas
                  Text(
                    'Rango de fechas',
                    style: Theme.of(ctx).textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                  const SizedBox(height: 8),
                  OutlinedButton.icon(
                    onPressed: () async {
                      final now = DateTime.now();
                      final picked = await showDateRangePicker(
                        context: ctx,
                        firstDate: DateTime(now.year - 5),
                        lastDate: now,
                        initialDateRange: tempRango,
                        locale: const Locale('es'),
                      );
                      if (picked != null) {
                        setSheetState(() => tempRango = picked);
                      }
                    },
                    icon: const Icon(Icons.calendar_today, size: 18),
                    label: Text(
                      tempRango == null
                          ? 'Seleccionar rango'
                          : '${dateLabelFormat.format(tempRango!.start)}  -  '
                              '${dateLabelFormat.format(tempRango!.end)}',
                    ),
                    style: OutlinedButton.styleFrom(
                      alignment: Alignment.centerLeft,
                      minimumSize: const Size(double.infinity, 48),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                  if (tempRango != null)
                    Align(
                      alignment: Alignment.centerRight,
                      child: TextButton(
                        onPressed: () => setSheetState(() => tempRango = null),
                        child: const Text('Quitar rango'),
                      ),
                    ),
                  const SizedBox(height: 24),

                  // Acciones
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () {
                            setSheetState(() {
                              tempEstado = null;
                              tempRango = null;
                            });
                          },
                          style: OutlinedButton.styleFrom(
                            minimumSize: const Size(0, 48),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          child: const Text('Limpiar'),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: ElevatedButton(
                          onPressed: () {
                            setState(() {
                              _estadoFiltro = tempEstado;
                              _rangoFechas = tempRango;
                            });
                            Navigator.pop(ctx);
                          },
                          style: ElevatedButton.styleFrom(
                            minimumSize: const Size(0, 48),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          child: const Text('Aplicar'),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  String _estadoLabel(EstadoTransaccion estado) {
    switch (estado) {
      case EstadoTransaccion.completada:
        return 'Completada';
      case EstadoTransaccion.pendiente:
        return 'Pendiente';
      case EstadoTransaccion.fallida:
        return 'Fallida';
    }
  }

  Widget _buildTransactionList(List<Transaction> transactions) {
    if (transactions.isEmpty) {
      final filtrando = _searchQuery.isNotEmpty || _hasActiveFilters;
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              filtrando ? Icons.search_off : Icons.receipt_long,
              size: 64,
              color: Colors.grey[300],
            ),
            const SizedBox(height: 16),
            Text(
              filtrando
                  ? 'No se encontraron transacciones'
                  : 'No hay transacciones',
              style: TextStyle(
                color: Colors.grey[500],
                fontSize: 16,
              ),
            ),
            if (filtrando) ...[
              const SizedBox(height: 8),
              TextButton(
                onPressed: () {
                  _searchController.clear();
                  setState(() {
                    _estadoFiltro = null;
                    _rangoFechas = null;
                  });
                },
                child: const Text('Limpiar búsqueda y filtros'),
              ),
            ],
          ],
        ),
      );
    }

    // Agrupar por fecha
    final grouped = <String, List<Transaction>>{};
    for (final t in transactions) {
      final dateKey = DateFormat('dd MMMM yyyy', 'es').format(t.fecha);
      grouped.putIfAbsent(dateKey, () => []).add(t);
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: grouped.length,
      itemBuilder: (context, index) {
        final dateKey = grouped.keys.toList()[index];
        final dayTransactions = grouped[dateKey]!;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Text(
                dateKey,
                style: TextStyle(
                  color: Colors.grey[600],
                  fontWeight: FontWeight.w600,
                  fontSize: 13,
                ),
              ),
            ),
            ...dayTransactions.map((t) => _buildTransactionCard(t)),
            const SizedBox(height: 8),
          ],
        );
      },
    );
  }

  Widget _buildTransactionCard(Transaction transaction) {
    final isPositive = transaction.monto > 0;
    final color = isPositive ? Colors.green : Colors.red;

    IconData icon;
    switch (transaction.tipo) {
      case TipoTransaccion.recarga:
        icon = Icons.add_circle_outline;
        break;
      case TipoTransaccion.pago:
        icon = Icons.shopping_cart_outlined;
        break;
      case TipoTransaccion.reembolso:
        icon = Icons.refresh;
        break;
    }

    String estadoText;
    Color estadoColor;
    switch (transaction.estado) {
      case EstadoTransaccion.completada:
        estadoText = 'Completada';
        estadoColor = Colors.green;
        break;
      case EstadoTransaccion.pendiente:
        estadoText = 'Pendiente';
        estadoColor = Colors.orange;
        break;
      case EstadoTransaccion.fallida:
        estadoText = 'Fallida';
        estadoColor = Colors.red;
        break;
    }

    return Card(
      elevation: 0,
      color: Theme.of(context).brightness == Brightness.dark
          ? Colors.grey[850]
          : Colors.grey[50],
      margin: const EdgeInsets.only(bottom: 8),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Container(
              width: 46,
              height: 46,
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: color, size: 22),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    transaction.descripcion,
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Text(
                        dateFormat.format(transaction.fecha),
                        style: TextStyle(color: Colors.grey[500], fontSize: 12),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: estadoColor.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          estadoText,
                          style: TextStyle(
                            color: estadoColor,
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            Text(
              '${isPositive ? "+" : ""}${currencyFormat.format(transaction.monto)}',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: color,
                fontSize: 15,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
