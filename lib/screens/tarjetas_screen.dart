import 'package:flutter/material.dart';
import '../models/tarjeta.dart';
import '../services/finanzas_service.dart';
import 'agregar_tarjeta_screen.dart';
import 'agregar_gasto_screen.dart';

class TarjetasScreen extends StatefulWidget {
  const TarjetasScreen({super.key});

  @override
  State<TarjetasScreen> createState() => _TarjetasScreenState();
}

class _TarjetasScreenState extends State<TarjetasScreen> {
  late FinanzasService _finanzasService;

  @override
  void initState() {
    super.initState();
    _finanzasService = FinanzasService();
  }

  @override
  Widget build(BuildContext context) {
    final tarjetas = _finanzasService.tarjetas;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Mis Tarjetas'),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () => _navegarAAgregarTarjeta(),
          ),
        ],
      ),
      body: tarjetas.isEmpty
          ? _buildEmptyState()
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: tarjetas.length,
              itemBuilder: (context, index) {
                return _buildTarjetaCard(tarjetas[index]);
              },
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _navegarAAgregarTarjeta(),
        backgroundColor: Colors.green,
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.credit_card_off, size: 100, color: Colors.grey.shade400),
          const SizedBox(height: 16),
          Text(
            'No tienes tarjetas registradas',
            style: TextStyle(
              fontSize: 18,
              color: Colors.grey.shade600,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Agrega tu primera tarjeta para comenzar',
            style: TextStyle(fontSize: 14, color: Colors.grey.shade500),
          ),
          const SizedBox(height: 24),
          ElevatedButton.icon(
            onPressed: () => _navegarAAgregarTarjeta(),
            icon: const Icon(Icons.add),
            label: const Text('Agregar Tarjeta'),
            style: ElevatedButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTarjetaCard(Tarjeta tarjeta) {
    final color = _getColorFromString(tarjeta.color);

    return Card(
      elevation: 4,
      margin: const EdgeInsets.only(bottom: 16),
      child: InkWell(
        onTap: () => _mostrarDetallesTarjeta(tarjeta),
        borderRadius: BorderRadius.circular(10),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10),
            gradient: LinearGradient(
              colors: [color, color.withOpacity(0.8)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          child: tarjeta.tipo == TipoTarjeta.debito
              ? _buildDebitoCard(tarjeta)
              : _buildCreditoCard(tarjeta),
        ),
      ),
    );
  }

  // Widget específico para tarjetas de débito
  Widget _buildDebitoCard(Tarjeta tarjeta) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Header de la tarjeta de débito
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  tarjeta.nombre,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  tarjeta.banco,
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.8),
                    fontSize: 14,
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.green.withOpacity(0.3),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    'DÉBITO',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            Icon(
              Icons.account_balance_wallet,
              color: Colors.white.withOpacity(0.8),
              size: 32,
            ),
          ],
        ),
        const SizedBox(height: 24),

        // Saldo principal - grande y centrado
        Center(
          child: Column(
            children: [
              Text(
                'Dinero Disponible',
                style: TextStyle(
                  color: Colors.white.withOpacity(0.8),
                  fontSize: 14,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                '\$${tarjeta.saldoActual.toStringAsFixed(0)}',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // Indicador de estado del saldo
        Center(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: tarjeta.saldoActual > 0
                  ? Colors.green.withOpacity(0.3)
                  : Colors.red.withOpacity(0.3),
              borderRadius: BorderRadius.circular(15),
            ),
            child: Text(
              tarjeta.saldoActual > 0 ? '✓ Fondos Disponibles' : '⚠ Sin Fondos',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 12,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ),
      ],
    );
  }

  // Widget específico para tarjetas de crédito
  Widget _buildCreditoCard(Tarjeta tarjeta) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Header de la tarjeta de crédito
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  tarjeta.nombre,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  tarjeta.banco,
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.8),
                    fontSize: 14,
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.blue.withOpacity(0.3),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    'CRÉDITO',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            Icon(
              Icons.credit_card,
              color: Colors.white.withOpacity(0.8),
              size: 32,
            ),
          ],
        ),
        const SizedBox(height: 20),

        // Información financiera de crédito
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            _buildInfoColumn(
              'Saldo Usado',
              '\$${tarjeta.saldoActual.toStringAsFixed(0)}',
            ),
            _buildInfoColumn(
              'Disponible',
              '\$${tarjeta.saldoDisponible.toStringAsFixed(0)}',
            ),
            _buildInfoColumn(
              'Límite',
              '\$${tarjeta.limiteCredito.toStringAsFixed(0)}',
            ),
          ],
        ),
        const SizedBox(height: 16),

        // Barra de progreso de uso
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Uso del límite',
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.8),
                    fontSize: 12,
                  ),
                ),
                Text(
                  '${tarjeta.porcentajeUso.toStringAsFixed(1)}%',
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.8),
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            LinearProgressIndicator(
              value: tarjeta.porcentajeUso / 100,
              backgroundColor: Colors.white.withOpacity(0.3),
              valueColor: AlwaysStoppedAnimation<Color>(
                tarjeta.cercaDelLimite ? Colors.red : Colors.white,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),

        // Fechas importantes
        Row(
          children: [
            Icon(
              Icons.calendar_today,
              color: Colors.white.withOpacity(0.7),
              size: 16,
            ),
            const SizedBox(width: 4),
            Text(
              'Corte: ${tarjeta.diaCorte} • Pago: ${tarjeta.diaPago}',
              style: TextStyle(
                color: Colors.white.withOpacity(0.8),
                fontSize: 12,
              ),
            ),
            const Spacer(),
            if (tarjeta.cercaDelLimite)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.red.shade300,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Text(
                  'Cerca del límite',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
          ],
        ),
      ],
    );
  }

  Widget _buildInfoColumn(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(color: Colors.white.withOpacity(0.7), fontSize: 12),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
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

  void _navegarAAgregarTarjeta() async {
    final resultado = await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const AgregarTarjetaScreen()),
    );

    if (resultado == true) {
      setState(() {}); // Actualizar la lista
    }
  }

  void _navegarAEditarTarjeta(Tarjeta tarjeta) async {
    final resultado = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => AgregarTarjetaScreen(tarjeta: tarjeta),
      ),
    );

    if (resultado == true) {
      setState(() {}); // Actualizar la lista
    }
  }

  void _mostrarDetallesTarjeta(Tarjeta tarjeta) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => _buildDetallesTarjeta(tarjeta),
    );
  }

  Widget _buildDetallesTarjeta(Tarjeta tarjeta) {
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
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      tarjeta.nombre,
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      tarjeta.banco,
                      style: TextStyle(
                        fontSize: 16,
                        color: Colors.grey.shade600,
                      ),
                    ),
                  ],
                ),
                Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.edit),
                      onPressed: () {
                        Navigator.pop(context);
                        _navegarAEditarTarjeta(tarjeta);
                      },
                    ),
                    IconButton(
                      icon: const Icon(Icons.delete, color: Colors.red),
                      onPressed: () {
                        Navigator.pop(context);
                        _mostrarDialogoEliminarTarjeta(tarjeta);
                      },
                    ),
                  ],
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
                  const Text(
                    'Información Detallada',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 16),

                  _buildDetailRow(
                    'Límite de Crédito',
                    '\$${tarjeta.limiteCredito.toStringAsFixed(0)}',
                  ),
                  _buildDetailRow(
                    'Saldo Usado',
                    '\$${tarjeta.saldoActual.toStringAsFixed(0)}',
                  ),
                  _buildDetailRow(
                    'Saldo Disponible',
                    '\$${tarjeta.saldoDisponible.toStringAsFixed(0)}',
                  ),
                  _buildDetailRow(
                    'Porcentaje de Uso',
                    '${tarjeta.porcentajeUso.toStringAsFixed(1)}%',
                  ),
                  _buildDetailRow('Día de Corte', tarjeta.diaCorte.toString()),
                  _buildDetailRow('Día de Pago', tarjeta.diaPago.toString()),
                  _buildDetailRow(
                    'Días hasta Corte',
                    '${tarjeta.diasHastaCorte()} días',
                  ),
                  _buildDetailRow(
                    'Días hasta Pago',
                    '${tarjeta.diasHastaPago()} días',
                  ),

                  const SizedBox(height: 20),

                  // Botones de acción específicos por tipo
                  if (tarjeta.tipo == TipoTarjeta.debito) ...[
                    // Botones para tarjetas de débito
                    Row(
                      children: [
                        Expanded(
                          child: ElevatedButton.icon(
                            onPressed: () => _recargarTarjeta(tarjeta),
                            icon: const Icon(Icons.add_circle),
                            label: const Text('Agregar Dinero'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.green,
                              foregroundColor: Colors.white,
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: ElevatedButton.icon(
                            onPressed: () => _hacerCompra(tarjeta),
                            icon: const Icon(Icons.shopping_cart),
                            label: const Text('Hacer Compra'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.blue,
                              foregroundColor: Colors.white,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ] else ...[
                    // Botones para tarjetas de crédito
                    Row(
                      children: [
                        Expanded(
                          child: ElevatedButton.icon(
                            onPressed: () {
                              Navigator.pop(context);
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => AgregarGastoScreen(
                                    tarjetaIdPredeterminada: tarjeta.id,
                                  ),
                                ),
                              ).then((value) {
                                if (value == true) {
                                  setState(() {}); // Actualizar datos
                                }
                              });
                            },
                            icon: const Icon(Icons.add_shopping_cart),
                            label: const Text('Agregar Gasto'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.orange,
                              foregroundColor: Colors.white,
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: () {
                              Navigator.pop(context);
                              // Ver historial de gastos
                            },
                            icon: const Icon(Icons.history),
                            label: const Text('Ver Historial'),
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(fontSize: 14, color: Colors.grey.shade700),
          ),
          Text(
            value,
            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
          ),
        ],
      ),
    );
  }

  void _mostrarDialogoEliminarTarjeta(Tarjeta tarjeta) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Eliminar Tarjeta'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '¿Estás seguro de que quieres eliminar la tarjeta "${tarjeta.nombre}"?',
              ),
              const SizedBox(height: 8),
              const Text(
                'Esta acción eliminará también todos los gastos asociados a esta tarjeta y no se puede deshacer.',
                style: TextStyle(color: Colors.red, fontSize: 12),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Cancelar'),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.of(context).pop();
                _eliminarTarjeta(tarjeta);
              },
              style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
              child: const Text(
                'Eliminar',
                style: TextStyle(color: Colors.white),
              ),
            ),
          ],
        );
      },
    );
  }

  Future<void> _eliminarTarjeta(Tarjeta tarjeta) async {
    try {
      await _finanzasService.eliminarTarjeta(tarjeta.id);
      setState(() {}); // Actualizar la lista

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Tarjeta "${tarjeta.nombre}" eliminada exitosamente'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error al eliminar la tarjeta: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  // Método para recargar dinero en tarjetas de débito
  void _recargarTarjeta(Tarjeta tarjeta) {
    Navigator.pop(context); // Cerrar modal

    showDialog(
      context: context,
      builder: (context) => _DialogoRecargarTarjeta(
        tarjeta: tarjeta,
        onRecargaRealizada: () {
          setState(() {}); // Actualizar datos
        },
      ),
    );
  }

  // Método para hacer compras con tarjetas de débito
  void _hacerCompra(Tarjeta tarjeta) {
    Navigator.pop(context); // Cerrar modal

    showDialog(
      context: context,
      builder: (context) => _DialogoHacerCompra(
        tarjeta: tarjeta,
        onCompraRealizada: () {
          setState(() {}); // Actualizar datos
        },
      ),
    );
  }
}

// Diálogo para recargar dinero
class _DialogoRecargarTarjeta extends StatefulWidget {
  final Tarjeta tarjeta;
  final VoidCallback onRecargaRealizada;

  const _DialogoRecargarTarjeta({
    required this.tarjeta,
    required this.onRecargaRealizada,
  });

  @override
  State<_DialogoRecargarTarjeta> createState() =>
      _DialogoRecargarTarjetaState();
}

class _DialogoRecargarTarjetaState extends State<_DialogoRecargarTarjeta> {
  final _montoController = TextEditingController();
  final _finanzasService = FinanzasService();

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text('Agregar Dinero a ${widget.tarjeta.nombre}'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Saldo actual: \$${widget.tarjeta.saldoActual.toStringAsFixed(0)}',
          ),
          const SizedBox(height: 15),
          TextField(
            controller: _montoController,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(
              labelText: 'Monto a agregar',
              prefixText: '\$ ',
              border: OutlineInputBorder(),
              hintText: 'Ingresa el monto',
            ),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancelar'),
        ),
        ElevatedButton(
          onPressed: () => _recargar(),
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.green,
            foregroundColor: Colors.white,
          ),
          child: const Text('Recargar'),
        ),
      ],
    );
  }

  void _recargar() async {
    final monto = double.tryParse(_montoController.text);

    if (monto == null || monto <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Por favor ingresa un monto válido'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    try {
      // Agregar dinero a la tarjeta
      final tarjetaActualizada = Tarjeta(
        id: widget.tarjeta.id,
        nombre: widget.tarjeta.nombre,
        banco: widget.tarjeta.banco,
        tipo: widget.tarjeta.tipo,
        limiteCredito: widget.tarjeta.limiteCredito,
        diaCorte: widget.tarjeta.diaCorte,
        diaPago: widget.tarjeta.diaPago,
        color: widget.tarjeta.color,
        saldoActual: widget.tarjeta.saldoActual + monto,
      );

      await _finanzasService.actualizarTarjeta(tarjetaActualizada);

      Navigator.of(context).pop();
      widget.onRecargaRealizada();

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            '✅ \$${monto.toStringAsFixed(0)} agregados a ${widget.tarjeta.nombre}',
          ),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red),
      );
    }
  }

  @override
  void dispose() {
    _montoController.dispose();
    super.dispose();
  }
}

// Diálogo para hacer compras
class _DialogoHacerCompra extends StatefulWidget {
  final Tarjeta tarjeta;
  final VoidCallback onCompraRealizada;

  const _DialogoHacerCompra({
    required this.tarjeta,
    required this.onCompraRealizada,
  });

  @override
  State<_DialogoHacerCompra> createState() => _DialogoHacerCompraState();
}

class _DialogoHacerCompraState extends State<_DialogoHacerCompra> {
  final _montoController = TextEditingController();
  final _descripcionController = TextEditingController();
  final _finanzasService = FinanzasService();

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text('Compra con ${widget.tarjeta.nombre}'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Dinero disponible: \$${widget.tarjeta.saldoActual.toStringAsFixed(0)}',
          ),
          const SizedBox(height: 15),
          TextField(
            controller: _descripcionController,
            decoration: const InputDecoration(
              labelText: 'Descripción de la compra',
              border: OutlineInputBorder(),
              hintText: 'ej: Supermercado',
            ),
          ),
          const SizedBox(height: 15),
          TextField(
            controller: _montoController,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(
              labelText: 'Monto de la compra',
              prefixText: '\$ ',
              border: OutlineInputBorder(),
              hintText: 'Ingresa el monto',
            ),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancelar'),
        ),
        ElevatedButton(
          onPressed: () => _realizarCompra(),
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.blue,
            foregroundColor: Colors.white,
          ),
          child: const Text('Comprar'),
        ),
      ],
    );
  }

  void _realizarCompra() async {
    final monto = double.tryParse(_montoController.text);
    final descripcion = _descripcionController.text.trim();

    if (monto == null || monto <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Por favor ingresa un monto válido'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    if (descripcion.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Por favor ingresa una descripción'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    if (monto > widget.tarjeta.saldoActual) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('❌ Dinero insuficiente en la tarjeta'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    try {
      // Descontar dinero de la tarjeta de débito
      final tarjetaActualizada = Tarjeta(
        id: widget.tarjeta.id,
        nombre: widget.tarjeta.nombre,
        banco: widget.tarjeta.banco,
        tipo: widget.tarjeta.tipo,
        limiteCredito: widget.tarjeta.limiteCredito,
        diaCorte: widget.tarjeta.diaCorte,
        diaPago: widget.tarjeta.diaPago,
        color: widget.tarjeta.color,
        saldoActual: widget.tarjeta.saldoActual - monto,
      );

      await _finanzasService.actualizarTarjeta(tarjetaActualizada);

      Navigator.of(context).pop();
      widget.onCompraRealizada();

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            '✅ Compra realizada: $descripcion - \$${monto.toStringAsFixed(0)}',
          ),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red),
      );
    }
  }

  @override
  void dispose() {
    _montoController.dispose();
    _descripcionController.dispose();
    super.dispose();
  }
}
