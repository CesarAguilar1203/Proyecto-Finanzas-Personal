import 'package:flutter/material.dart';
import '../services/finanzas_service.dart';
import '../services/configuracion_service.dart';
import '../models/gasto.dart';
import '../models/deuda.dart';
import '../models/tarjeta.dart';

class ReportesScreen extends StatefulWidget {
  const ReportesScreen({super.key});

  @override
  ReportesScreenState createState() => ReportesScreenState();
}

class ReportesScreenState extends State<ReportesScreen> {
  final FinanzasService _finanzasService = FinanzasService();
  final ConfiguracionService _configService = ConfiguracionService();

  bool _cargando = false;
  DateTime? _fechaInicio;
  DateTime? _fechaFin;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Reportes'),
        backgroundColor: Colors.blue[600],
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Reportes Financieros',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 20),

            // Selector de período
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Período del Reporte (Opcional)',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: _buildSelectorFecha(
                            'Fecha Inicio',
                            _fechaInicio,
                            (fecha) => setState(() => _fechaInicio = fecha),
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: _buildSelectorFecha(
                            'Fecha Fin',
                            _fechaFin,
                            (fecha) => setState(() => _fechaFin = fecha),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          TextButton(
                            onPressed: () => _establecerPeriodoRapido(30),
                            child: const Text('Últimos 30 días'),
                          ),
                          TextButton(
                            onPressed: () => _establecerPeriodoRapido(90),
                            child: const Text('Últimos 3 meses'),
                          ),
                          TextButton(
                            onPressed: () => _limpiarPeriodo(),
                            child: const Text('Limpiar'),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 20),

            // Botones de reportes
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  children: [
                    _buildBotonReporte(
                      'Reporte de Gastos',
                      'Ver resumen detallado de tus gastos',
                      Icons.receipt_long,
                      Colors.green,
                      _generarReporteGastos,
                    ),
                    _buildBotonReporte(
                      'Reporte de Deudas',
                      'Analizar el estado de tus deudas',
                      Icons.credit_card,
                      Colors.red,
                      _generarReporteDeudas,
                    ),
                    _buildBotonReporte(
                      'Reporte Completo',
                      'Resumen general de todas tus finanzas',
                      Icons.assessment,
                      Colors.blue,
                      _generarReporteCompleto,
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

  Widget _buildSelectorFecha(
    String label,
    DateTime? fecha,
    Function(DateTime) onChanged,
  ) {
    return OutlinedButton(
      onPressed: () async {
        final fechaSeleccionada = await showDatePicker(
          context: context,
          initialDate: fecha ?? DateTime.now(),
          firstDate: DateTime(2020),
          lastDate: DateTime.now().add(const Duration(days: 365)),
        );
        if (fechaSeleccionada != null) {
          onChanged(fechaSeleccionada);
        }
      },
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: const TextStyle(fontSize: 12)),
          const SizedBox(height: 4),
          Text(
            fecha != null
                ? '${fecha!.day}/${fecha!.month}/${fecha!.year}'
                : 'Seleccionar',
          ),
        ],
      ),
    );
  }

  Widget _buildBotonReporte(
    String titulo,
    String descripcion,
    IconData icono,
    Color color,
    VoidCallback onPressed,
  ) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 8),
      child: InkWell(
        onTap: _cargando ? null : onPressed,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icono, color: color, size: 28),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      titulo,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      descripcion,
                      style: TextStyle(fontSize: 14, color: Colors.grey[600]),
                    ),
                  ],
                ),
              ),
              if (_cargando)
                const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              else
                const Icon(Icons.arrow_forward_ios, size: 16),
            ],
          ),
        ),
      ),
    );
  }

  void _establecerPeriodoRapido(int dias) {
    final ahora = DateTime.now();
    setState(() {
      _fechaFin = ahora;
      _fechaInicio = ahora.subtract(Duration(days: dias));
    });
  }

  void _limpiarPeriodo() {
    setState(() {
      _fechaInicio = null;
      _fechaFin = null;
    });
  }

  Future<void> _generarReporteGastos() async {
    setState(() => _cargando = true);

    try {
      final gastos = _finanzasService.gastos;
      final gastosFiltrados = _filtrarPorFechas(gastos);

      _mostrarResumenGastos(gastosFiltrados);
    } catch (e) {
      _mostrarError('Error al generar reporte: $e');
    } finally {
      setState(() => _cargando = false);
    }
  }

  Future<void> _generarReporteDeudas() async {
    setState(() => _cargando = true);

    try {
      final deudas = _finanzasService.deudas;
      _mostrarResumenDeudas(deudas);
    } catch (e) {
      _mostrarError('Error al generar reporte: $e');
    } finally {
      setState(() => _cargando = false);
    }
  }

  Future<void> _generarReporteCompleto() async {
    setState(() => _cargando = true);

    try {
      final gastos = _finanzasService.gastos;
      final gastosFiltrados = _filtrarPorFechas(gastos);
      final deudas = _finanzasService.deudas;
      final tarjetas = _finanzasService.tarjetas;

      _mostrarResumenCompleto(gastosFiltrados, deudas, tarjetas);
    } catch (e) {
      _mostrarError('Error al generar reporte: $e');
    } finally {
      setState(() => _cargando = false);
    }
  }

  List<Gasto> _filtrarPorFechas(List<Gasto> gastos) {
    if (_fechaInicio == null || _fechaFin == null) return gastos;

    return gastos
        .where(
          (gasto) =>
              gasto.fecha.isAfter(
                _fechaInicio!.subtract(const Duration(days: 1)),
              ) &&
              gasto.fecha.isBefore(_fechaFin!.add(const Duration(days: 1))),
        )
        .toList();
  }

  void _mostrarResumenGastos(List<Gasto> gastos) {
    final total = gastos.fold(0.0, (sum, gasto) => sum + gasto.monto);
    final porCategoria = <CategoriaGasto, double>{};

    for (final gasto in gastos) {
      porCategoria[gasto.categoria] =
          (porCategoria[gasto.categoria] ?? 0) + gasto.monto;
    }

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Resumen de Gastos'),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('Total de gastos: \$${total.toStringAsFixed(2)}'),
              Text('Cantidad de transacciones: ${gastos.length}'),
              const SizedBox(height: 16),
              const Text(
                'Por categoría:',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              ...porCategoria.entries.map(
                (entry) => Text(
                  '${entry.key.icono} ${entry.key.nombre}: \$${entry.value.toStringAsFixed(2)}',
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cerrar'),
          ),
        ],
      ),
    );
  }

  void _mostrarResumenDeudas(List<Deuda> deudas) {
    final total = deudas.fold(0.0, (sum, deuda) => sum + deuda.montoActual);
    final vencidas = deudas.where((d) => d.estaVencida).length;

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Resumen de Deudas'),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('Total adeudado: \$${total.toStringAsFixed(2)}'),
              Text('Cantidad de deudas: ${deudas.length}'),
              Text('Deudas vencidas: $vencidas'),
              const SizedBox(height: 16),
              const Text(
                'Detalle:',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              ...deudas.map(
                (deuda) => Text(
                  '${deuda.tipo.icono} ${deuda.nombre}: \$${deuda.montoActual.toStringAsFixed(2)}',
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cerrar'),
          ),
        ],
      ),
    );
  }

  void _mostrarResumenCompleto(
    List<Gasto> gastos,
    List<Deuda> deudas,
    List<Tarjeta> tarjetas,
  ) {
    final totalGastos = gastos.fold(0.0, (sum, gasto) => sum + gasto.monto);
    final totalDeudas = deudas.fold(
      0.0,
      (sum, deuda) => sum + deuda.montoActual,
    );

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Resumen Completo'),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('💳 Tarjetas registradas: ${tarjetas.length}'),
              Text('💸 Total gastos: \$${totalGastos.toStringAsFixed(2)}'),
              Text('💰 Total deudas: \$${totalDeudas.toStringAsFixed(2)}'),
              Text('📊 Transacciones: ${gastos.length}'),
              const SizedBox(height: 16),
              Text(
                'Balance: \$${(totalDeudas - totalGastos).toStringAsFixed(2)}',
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cerrar'),
          ),
        ],
      ),
    );
  }

  void _mostrarError(String mensaje) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(mensaje), backgroundColor: Colors.red),
    );
  }
}
