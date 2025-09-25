import 'package:flutter/material.dart';
import '../models/gasto.dart';
import '../models/tarjeta.dart';
import '../services/finanzas_service.dart';
import 'agregar_gasto_screen.dart';

class GastosScreen extends StatefulWidget {
  const GastosScreen({super.key});

  @override
  State<GastosScreen> createState() => _GastosScreenState();
}

class _GastosScreenState extends State<GastosScreen>
    with TickerProviderStateMixin {
  late FinanzasService _finanzasService;
  late TabController _tabController;

  CategoriaGasto? _filtroCategoria;
  String? _filtroTarjeta;
  DateTime _fechaInicio = DateTime.now().subtract(const Duration(days: 30));
  DateTime _fechaFin = DateTime.now();

  @override
  void initState() {
    super.initState();
    _finanzasService = FinanzasService();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Gastos'),
        centerTitle: true,
        bottom: TabBar(
          controller: _tabController,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white70,
          indicatorColor: Colors.white,
          tabs: const [
            Tab(text: 'Recientes', icon: Icon(Icons.schedule)),
            Tab(text: 'Por Categoría', icon: Icon(Icons.category)),
            Tab(text: 'Por Tarjeta', icon: Icon(Icons.credit_card)),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.filter_list),
            onPressed: _mostrarFiltros,
          ),
        ],
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildGastosRecientes(),
          _buildGastosPorCategoria(),
          _buildGastosPorTarjeta(),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _navegarAAgregarGasto(),
        backgroundColor: Colors.green,
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildGastosRecientes() {
    final gastos = _obtenerGastosFiltrados()
      ..sort((a, b) => b.fecha.compareTo(a.fecha)); // Más recientes primero

    if (gastos.isEmpty) {
      return _buildEmptyState('No hay gastos registrados');
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: gastos.length,
      itemBuilder: (context, index) {
        final gasto = gastos[index];
        final tarjeta = _finanzasService.obtenerTarjeta(gasto.tarjetaId);
        return _buildGastoCard(gasto, tarjeta);
      },
    );
  }

  Widget _buildGastosPorCategoria() {
    final gastos = _obtenerGastosFiltrados();
    final gastosPorCategoria = <CategoriaGasto, List<Gasto>>{};

    for (final gasto in gastos) {
      gastosPorCategoria.putIfAbsent(gasto.categoria, () => []).add(gasto);
    }

    if (gastosPorCategoria.isEmpty) {
      return _buildEmptyState('No hay gastos en las categorías seleccionadas');
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: gastosPorCategoria.length,
      itemBuilder: (context, index) {
        final categoria = gastosPorCategoria.keys.elementAt(index);
        final gastosCategoria = gastosPorCategoria[categoria]!;
        final totalCategoria = gastosCategoria.fold(
          0.0,
          (sum, g) => sum + g.monto,
        );

        return _buildCategoriaSection(
          categoria,
          gastosCategoria,
          totalCategoria,
        );
      },
    );
  }

  Widget _buildGastosPorTarjeta() {
    final gastos = _obtenerGastosFiltrados();
    final gastosPorTarjeta = <String, List<Gasto>>{};

    for (final gasto in gastos) {
      gastosPorTarjeta.putIfAbsent(gasto.tarjetaId, () => []).add(gasto);
    }

    if (gastosPorTarjeta.isEmpty) {
      return _buildEmptyState('No hay gastos en las tarjetas seleccionadas');
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: gastosPorTarjeta.length,
      itemBuilder: (context, index) {
        final tarjetaId = gastosPorTarjeta.keys.elementAt(index);
        final gastosTarjeta = gastosPorTarjeta[tarjetaId]!;
        final tarjeta = _finanzasService.obtenerTarjeta(tarjetaId);
        final totalTarjeta = gastosTarjeta.fold(0.0, (sum, g) => sum + g.monto);

        return _buildTarjetaSection(tarjeta, gastosTarjeta, totalTarjeta);
      },
    );
  }

  Widget _buildEmptyState(String mensaje) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.receipt_long_outlined,
            size: 100,
            color: Colors.grey.shade400,
          ),
          const SizedBox(height: 16),
          Text(
            mensaje,
            style: TextStyle(
              fontSize: 18,
              color: Colors.grey.shade600,
              fontWeight: FontWeight.w500,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          Text(
            'Agrega tu primer gasto para comenzar',
            style: TextStyle(fontSize: 14, color: Colors.grey.shade500),
          ),
          const SizedBox(height: 24),
          ElevatedButton.icon(
            onPressed: () => _navegarAAgregarGasto(),
            icon: const Icon(Icons.add),
            label: const Text('Agregar Gasto'),
            style: ElevatedButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGastoCard(Gasto gasto, Tarjeta? tarjeta) {
    return Card(
      elevation: 2,
      margin: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        onTap: () => _mostrarDetallesGasto(gasto, tarjeta),
        borderRadius: BorderRadius.circular(10),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              // Icono de categoría
              Container(
                width: 50,
                height: 50,
                decoration: BoxDecoration(
                  color: _getCategoryColor(gasto.categoria).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(25),
                ),
                child: Center(
                  child: Text(
                    gasto.categoria.icono,
                    style: const TextStyle(fontSize: 20),
                  ),
                ),
              ),
              const SizedBox(width: 16),

              // Información del gasto
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      gasto.descripcion,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Text(
                          gasto.categoria.nombre,
                          style: TextStyle(
                            fontSize: 12,
                            color: _getCategoryColor(gasto.categoria),
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        if (tarjeta != null) ...[
                          const Text(' • ', style: TextStyle(fontSize: 12)),
                          Text(
                            tarjeta.nombre,
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.grey.shade600,
                            ),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      _formatearFecha(gasto.fecha),
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey.shade500,
                      ),
                    ),
                  ],
                ),
              ),

              // Monto
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    '\$${gasto.monto.toStringAsFixed(0)}',
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.red,
                    ),
                  ),
                  if (gasto.esPagoEnCuotas) ...[
                    const SizedBox(height: 4),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.blue.shade100,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        '${gasto.cuotaActual}/${gasto.numeroCuotas}',
                        style: TextStyle(
                          fontSize: 10,
                          color: Colors.blue.shade700,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCategoriaSection(
    CategoriaGasto categoria,
    List<Gasto> gastos,
    double total,
  ) {
    return Card(
      elevation: 2,
      margin: const EdgeInsets.only(bottom: 16),
      child: Column(
        children: [
          // Header de categoría
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: _getCategoryColor(categoria).withOpacity(0.1),
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(10),
                topRight: Radius.circular(10),
              ),
            ),
            child: Row(
              children: [
                Text(categoria.icono, style: const TextStyle(fontSize: 24)),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    categoria.nombre,
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: _getCategoryColor(categoria),
                    ),
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      '\$${total.toStringAsFixed(0)}',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: _getCategoryColor(categoria),
                      ),
                    ),
                    Text(
                      '${gastos.length} gasto${gastos.length != 1 ? 's' : ''}',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey.shade600,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          // Lista de gastos
          ...gastos.take(3).map((gasto) {
            final tarjeta = _finanzasService.obtenerTarjeta(gasto.tarjetaId);
            return _buildGastoCard(gasto, tarjeta);
          }),

          if (gastos.length > 3)
            Padding(
              padding: const EdgeInsets.all(16),
              child: TextButton(
                onPressed: () {
                  // Mostrar todos los gastos de esta categoría
                },
                child: Text('Ver ${gastos.length - 3} más'),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildTarjetaSection(
    Tarjeta? tarjeta,
    List<Gasto> gastos,
    double total,
  ) {
    final nombreTarjeta = tarjeta?.nombre ?? 'Tarjeta no encontrada';
    final colorTarjeta = tarjeta != null
        ? _getColorFromString(tarjeta.color)
        : Colors.grey;

    return Card(
      elevation: 2,
      margin: const EdgeInsets.only(bottom: 16),
      child: Column(
        children: [
          // Header de tarjeta
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: colorTarjeta.withOpacity(0.1),
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(10),
                topRight: Radius.circular(10),
              ),
            ),
            child: Row(
              children: [
                Icon(Icons.credit_card, color: colorTarjeta, size: 24),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        nombreTarjeta,
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: colorTarjeta,
                        ),
                      ),
                      if (tarjeta != null)
                        Text(
                          tarjeta.banco,
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey.shade600,
                          ),
                        ),
                    ],
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      '\$${total.toStringAsFixed(0)}',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: colorTarjeta,
                      ),
                    ),
                    Text(
                      '${gastos.length} gasto${gastos.length != 1 ? 's' : ''}',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey.shade600,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          // Lista de gastos
          ...gastos.take(3).map((gasto) {
            return _buildGastoCard(gasto, tarjeta);
          }),

          if (gastos.length > 3)
            Padding(
              padding: const EdgeInsets.all(16),
              child: TextButton(
                onPressed: () {
                  // Mostrar todos los gastos de esta tarjeta
                },
                child: Text('Ver ${gastos.length - 3} más'),
              ),
            ),
        ],
      ),
    );
  }

  List<Gasto> _obtenerGastosFiltrados() {
    var gastos = _finanzasService.gastos.where((gasto) {
      // Filtro por fecha
      if (gasto.fecha.isBefore(_fechaInicio) ||
          gasto.fecha.isAfter(_fechaFin)) {
        return false;
      }

      // Filtro por categoría
      if (_filtroCategoria != null && gasto.categoria != _filtroCategoria) {
        return false;
      }

      // Filtro por tarjeta
      if (_filtroTarjeta != null && gasto.tarjetaId != _filtroTarjeta) {
        return false;
      }

      return true;
    }).toList();

    return gastos;
  }

  Color _getCategoryColor(CategoriaGasto categoria) {
    switch (categoria) {
      case CategoriaGasto.alimentacion:
        return Colors.orange.shade600;
      case CategoriaGasto.transporte:
        return Colors.blue.shade600;
      case CategoriaGasto.entretenimiento:
        return Colors.purple.shade600;
      case CategoriaGasto.salud:
        return Colors.red.shade600;
      case CategoriaGasto.compras:
        return Colors.pink.shade600;
      case CategoriaGasto.servicios:
        return Colors.teal.shade600;
      case CategoriaGasto.educacion:
        return Colors.indigo.shade600;
      case CategoriaGasto.hogar:
        return Colors.brown.shade600;
      case CategoriaGasto.viajes:
        return Colors.green.shade600;
      case CategoriaGasto.otros:
        return Colors.grey.shade600;
    }
  }

  Color _getColorFromString(String colorName) {
    switch (colorName.toLowerCase()) {
      case 'blue':
        return Colors.blue.shade600;
      case 'red':
        return Colors.red.shade600;
      case 'green':
        return Colors.green.shade600;
      case 'purple':
        return Colors.purple.shade600;
      case 'orange':
        return Colors.orange.shade600;
      case 'pink':
        return Colors.pink.shade600;
      case 'gold':
        return Colors.amber.shade700;
      case 'teal':
        return Colors.teal.shade600;
      default:
        return Colors.blue.shade600;
    }
  }

  String _formatearFecha(DateTime fecha) {
    final ahora = DateTime.now();
    final diferencia = ahora.difference(fecha).inDays;

    if (diferencia == 0) return 'Hoy';
    if (diferencia == 1) return 'Ayer';
    if (diferencia < 7) return 'Hace $diferencia días';

    return '${fecha.day}/${fecha.month}/${fecha.year}';
  }

  void _navegarAAgregarGasto() async {
    final resultado = await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const AgregarGastoScreen()),
    );

    if (resultado == true) {
      setState(() {}); // Actualizar la lista
    }
  }

  void _mostrarFiltros() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => _buildFiltrosSheet(),
    );
  }

  Widget _buildFiltrosSheet() {
    return StatefulBuilder(
      builder: (context, setModalState) {
        return Container(
          height: MediaQuery.of(context).size.height * 0.7,
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(20),
              topRight: Radius.circular(20),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Handle bar
              Center(
                child: Container(
                  margin: const EdgeInsets.only(top: 12),
                  height: 4,
                  width: 40,
                  decoration: BoxDecoration(
                    color: Colors.grey.shade300,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),

              // Header
              Padding(
                padding: const EdgeInsets.all(20),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Filtros',
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    TextButton(
                      onPressed: () {
                        setModalState(() {
                          _filtroCategoria = null;
                          _filtroTarjeta = null;
                          _fechaInicio = DateTime.now().subtract(
                            const Duration(days: 30),
                          );
                          _fechaFin = DateTime.now();
                        });
                      },
                      child: const Text('Limpiar'),
                    ),
                  ],
                ),
              ),

              const Divider(height: 1),

              // Filtros
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Filtro por categoría
                      const Text(
                        'Categoría',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          FilterChip(
                            label: const Text('Todas'),
                            selected: _filtroCategoria == null,
                            onSelected: (selected) {
                              setModalState(() {
                                _filtroCategoria = null;
                              });
                            },
                          ),
                          ...CategoriaGasto.values.map((categoria) {
                            return FilterChip(
                              label: Text(categoria.nombre),
                              selected: _filtroCategoria == categoria,
                              onSelected: (selected) {
                                setModalState(() {
                                  _filtroCategoria = selected
                                      ? categoria
                                      : null;
                                });
                              },
                            );
                          }),
                        ],
                      ),
                      const SizedBox(height: 20),

                      // Filtro por tarjeta
                      const Text(
                        'Tarjeta',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          FilterChip(
                            label: const Text('Todas'),
                            selected: _filtroTarjeta == null,
                            onSelected: (selected) {
                              setModalState(() {
                                _filtroTarjeta = null;
                              });
                            },
                          ),
                          ..._finanzasService.tarjetas.map((tarjeta) {
                            return FilterChip(
                              label: Text(tarjeta.nombre),
                              selected: _filtroTarjeta == tarjeta.id,
                              onSelected: (selected) {
                                setModalState(() {
                                  _filtroTarjeta = selected ? tarjeta.id : null;
                                });
                              },
                            );
                          }),
                        ],
                      ),
                    ],
                  ),
                ),
              ),

              // Botón aplicar
              Padding(
                padding: const EdgeInsets.all(20),
                child: SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.pop(context);
                      setState(() {}); // Aplicar filtros
                    },
                    child: const Text('Aplicar Filtros'),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  void _mostrarDetallesGasto(Gasto gasto, Tarjeta? tarjeta) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        height: MediaQuery.of(context).size.height * 0.6,
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(20),
            topRight: Radius.circular(20),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Handle bar
            Center(
              child: Container(
                margin: const EdgeInsets.only(top: 12),
                height: 4,
                width: 40,
                decoration: BoxDecoration(
                  color: Colors.grey.shade300,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),

            // Header
            Padding(
              padding: const EdgeInsets.all(20),
              child: Row(
                children: [
                  Container(
                    width: 60,
                    height: 60,
                    decoration: BoxDecoration(
                      color: _getCategoryColor(
                        gasto.categoria,
                      ).withOpacity(0.1),
                      borderRadius: BorderRadius.circular(30),
                    ),
                    child: Center(
                      child: Text(
                        gasto.categoria.icono,
                        style: const TextStyle(fontSize: 24),
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          gasto.descripcion,
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          gasto.categoria.nombre,
                          style: TextStyle(
                            fontSize: 14,
                            color: _getCategoryColor(gasto.categoria),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Text(
                    '\$${gasto.monto.toStringAsFixed(0)}',
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Colors.red,
                    ),
                  ),
                ],
              ),
            ),

            const Divider(height: 1),

            // Detalles
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildDetailRow('Fecha', _formatearFecha(gasto.fecha)),
                    if (tarjeta != null)
                      _buildDetailRow('Tarjeta', tarjeta.nombre),
                    if (gasto.esPagoEnCuotas)
                      _buildDetailRow(
                        'Cuotas',
                        '${gasto.cuotaActual}/${gasto.numeroCuotas} - \$${gasto.montoCuotaActual.toStringAsFixed(0)} c/u',
                      ),
                    if (gasto.notas != null && gasto.notas!.isNotEmpty)
                      _buildDetailRow('Notas', gasto.notas!),

                    const SizedBox(height: 20),

                    // Botones de acción
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: () {
                              Navigator.pop(context);
                              // Navegar a editar gasto
                            },
                            icon: const Icon(Icons.edit),
                            label: const Text('Editar'),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: ElevatedButton.icon(
                            onPressed: () {
                              Navigator.pop(context);
                              // Eliminar gasto
                              _confirmarEliminarGasto(gasto);
                            },
                            icon: const Icon(Icons.delete),
                            label: const Text('Eliminar'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.red,
                              foregroundColor: Colors.white,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 80,
            child: Text(
              label,
              style: TextStyle(fontSize: 14, color: Colors.grey.shade600),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
            ),
          ),
        ],
      ),
    );
  }

  void _confirmarEliminarGasto(Gasto gasto) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Eliminar Gasto'),
          content: Text(
            '¿Estás seguro de que deseas eliminar el gasto "${gasto.descripcion}"?\n\nEsta acción no se puede deshacer.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancelar'),
            ),
            ElevatedButton(
              onPressed: () {
                _finanzasService.eliminarGasto(gasto.id);
                Navigator.pop(context);
                setState(() {});
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Gasto eliminado correctamente'),
                    backgroundColor: Colors.red,
                  ),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
              ),
              child: const Text('Eliminar'),
            ),
          ],
        );
      },
    );
  }
}
