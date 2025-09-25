import 'package:flutter/material.dart';
import '../models/pago.dart';
import '../models/tarjeta.dart';
import '../services/finanzas_service.dart';

class PagosScreen extends StatefulWidget {
  const PagosScreen({super.key});

  @override
  State<PagosScreen> createState() => _PagosScreenState();
}

class _PagosScreenState extends State<PagosScreen> {
  final FinanzasService _finanzasService = FinanzasService();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Pagos Automáticos'),
        centerTitle: true,
        backgroundColor: Colors.indigo,
        foregroundColor: Colors.white,
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          setState(() {});
        },
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Resumen de efectivo disponible
              _buildResumenEfectivo(),
              const SizedBox(height: 20),

              // Tarjetas de crédito con deudas
              _buildTarjetasCredito(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildResumenEfectivo() {
    final efectivoTotal = _finanzasService.dineroDisponibleDebito;
    final deudaTotal = _finanzasService.deudaTotalCredito;
    final puedePagar = efectivoTotal >= deudaTotal;

    return Card(
      elevation: 4,
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(10),
          gradient: LinearGradient(
            colors: puedePagar
                ? [Colors.green.shade600, Colors.green.shade400]
                : [Colors.orange.shade600, Colors.orange.shade400],
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              '💰 Efectivo Disponible',
              style: TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 15),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _buildResumenItem(
                  'Efectivo',
                  '\$${efectivoTotal.toStringAsFixed(0)}',
                ),
                _buildResumenItem(
                  'Deuda Total',
                  '\$${deudaTotal.toStringAsFixed(0)}',
                ),
                _buildResumenItem(
                  'Estado',
                  puedePagar ? '✅ Suficiente' : '⚠️ Insuficiente',
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildResumenItem(String label, String value) {
    return Column(
      children: [
        Text(
          value,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 14,
            fontWeight: FontWeight.bold,
          ),
          textAlign: TextAlign.center,
        ),
        Text(
          label,
          style: TextStyle(color: Colors.white.withOpacity(0.8), fontSize: 11),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  Widget _buildTarjetasCredito() {
    final tarjetasCredito = _finanzasService.tarjetas
        .where((t) => t.tipo == TipoTarjeta.credito)
        .toList();

    if (tarjetasCredito.isEmpty) {
      return Card(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              Icon(Icons.credit_card_off, color: Colors.grey, size: 48),
              const SizedBox(height: 10),
              const Text(
                'Sin Tarjetas de Crédito',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              Text(
                'Agrega tarjetas de crédito en la sección Tarjetas',
                style: TextStyle(color: Colors.grey.shade600),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '💳 Tarjetas de Crédito',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 10),
        ...tarjetasCredito.map((tarjeta) => _buildTarjetaCard(tarjeta)),
      ],
    );
  }

  Widget _buildTarjetaCard(Tarjeta tarjeta) {
    final tieneDeuda = tarjeta.saldoActual > 0;
    final puedePagear =
        _finanzasService.dineroDisponibleDebito >= tarjeta.saldoActual;
    final porcentajeUso = tarjeta.limiteCredito > 0
        ? (tarjeta.saldoActual / tarjeta.limiteCredito * 100).clamp(0, 100)
        : 0.0;

    return Card(
      color: tieneDeuda
          ? (puedePagear ? Colors.blue.shade50 : Colors.red.shade50)
          : Colors.green.shade50,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10),
        side: BorderSide(
          color: tieneDeuda
              ? (puedePagear ? Colors.blue.shade300 : Colors.red.shade300)
              : Colors.green.shade300,
          width: 1,
        ),
      ),
      margin: const EdgeInsets.only(bottom: 10),
      child: Padding(
        padding: const EdgeInsets.all(15),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '💳 ${tarjeta.nombre}',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        tarjeta.banco,
                        style: TextStyle(
                          color: Colors.grey.shade600,
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      'Deuda: \$${tarjeta.saldoActual.toStringAsFixed(0)}',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: tieneDeuda ? Colors.red : Colors.green,
                      ),
                    ),
                    Text(
                      'Límite: \$${tarjeta.limiteCredito.toStringAsFixed(0)}',
                      style: TextStyle(
                        color: Colors.grey.shade600,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ],
            ),

            if (tieneDeuda) ...[
              const SizedBox(height: 15),

              // Barra de progreso del uso
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Uso: ${porcentajeUso.toStringAsFixed(1)}%'),
                      Text('Pago: ${_obtenerDiaPago(tarjeta)}'),
                    ],
                  ),
                  const SizedBox(height: 5),
                  LinearProgressIndicator(
                    value: porcentajeUso / 100,
                    backgroundColor: Colors.grey.shade300,
                    valueColor: AlwaysStoppedAnimation<Color>(
                      porcentajeUso > 80
                          ? Colors.red
                          : porcentajeUso > 60
                          ? Colors.orange
                          : Colors.blue,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 15),

              // Botones de acción
              Row(
                children: [
                  Expanded(
                    flex: 2,
                    child: ElevatedButton.icon(
                      onPressed: puedePagear
                          ? () => _pagarCompleto(tarjeta)
                          : null,
                      icon: const Icon(Icons.payment, size: 16),
                      label: const Text('Pagar Todo'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.green,
                        foregroundColor: Colors.white,
                        disabledBackgroundColor: Colors.grey.shade300,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () => _pagarParcial(tarjeta),
                      icon: const Icon(Icons.attach_money, size: 16),
                      label: const Text('Parcial'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.blue,
                        foregroundColor: Colors.white,
                      ),
                    ),
                  ),
                ],
              ),
            ] else ...[
              const SizedBox(height: 10),
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Colors.green.shade100,
                  borderRadius: BorderRadius.circular(5),
                ),
                child: Row(
                  children: [
                    Icon(Icons.check_circle, color: Colors.green, size: 20),
                    const SizedBox(width: 10),
                    const Text(
                      'Sin deuda pendiente',
                      style: TextStyle(
                        color: Colors.green,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  String _obtenerDiaPago(Tarjeta tarjeta) {
    final hoy = DateTime.now();
    final proximoPago = DateTime(hoy.year, hoy.month, tarjeta.diaPago);
    final pagoFinal = proximoPago.isBefore(hoy)
        ? DateTime(hoy.year, hoy.month + 1, tarjeta.diaPago)
        : proximoPago;

    final dias = pagoFinal.difference(hoy).inDays;
    return dias == 0 ? 'Hoy' : 'En $dias días';
  }

  Future<void> _pagarCompleto(Tarjeta tarjeta) async {
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Pagar Tarjeta Completa'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Tarjeta: ${tarjeta.nombre}'),
            Text('Monto: \$${tarjeta.saldoActual.toStringAsFixed(0)}'),
            const SizedBox(height: 10),
            Text(
              'Se descontará automáticamente del efectivo disponible.',
              style: TextStyle(color: Colors.grey.shade600),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Pagar'),
          ),
        ],
      ),
    );

    if (confirmar == true) {
      final exito = await _finanzasService.pagarTarjetaAutomatico(tarjeta.id);

      if (exito) {
        setState(() {});
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('✅ ${tarjeta.nombre} pagada exitosamente'),
            backgroundColor: Colors.green,
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('❌ Error: Efectivo insuficiente'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _pagarParcial(Tarjeta tarjeta) async {
    final controlador = TextEditingController();

    final montoPago = await showDialog<double>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Pago Parcial'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Tarjeta: ${tarjeta.nombre}'),
            Text('Deuda actual: \$${tarjeta.saldoActual.toStringAsFixed(0)}'),
            Text(
              'Efectivo disponible: \$${_finanzasService.dineroDisponibleDebito.toStringAsFixed(0)}',
            ),
            const SizedBox(height: 15),
            TextField(
              controller: controlador,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Monto a pagar',
                prefixText: '\$ ',
                border: OutlineInputBorder(),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(null),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () {
              final monto = double.tryParse(controlador.text);
              Navigator.of(context).pop(monto);
            },
            child: const Text('Pagar'),
          ),
        ],
      ),
    );

    if (montoPago != null && montoPago > 0) {
      if (montoPago > tarjeta.saldoActual) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('❌ El monto no puede ser mayor a la deuda'),
            backgroundColor: Colors.orange,
          ),
        );
        return;
      }

      final exito = await _finanzasService.pagarTarjetaAutomatico(
        tarjeta.id,
        montoPago: montoPago,
      );

      if (exito) {
        setState(() {});
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              '✅ Pago de \$${montoPago.toStringAsFixed(0)} realizado',
            ),
            backgroundColor: Colors.green,
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('❌ Error: Efectivo insuficiente'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }
}
