import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/tarjeta.dart';
import '../services/finanzas_service.dart';

class AgregarTarjetaScreen extends StatefulWidget {
  final Tarjeta? tarjeta; // null = agregar nueva, != null = editar existente

  const AgregarTarjetaScreen({super.key, this.tarjeta});

  @override
  State<AgregarTarjetaScreen> createState() => _AgregarTarjetaScreenState();
}

class _AgregarTarjetaScreenState extends State<AgregarTarjetaScreen> {
  final _formKey = GlobalKey<FormState>();
  late FinanzasService _finanzasService;

  // Controladores de texto
  final _nombreController = TextEditingController();
  final _bancoController = TextEditingController();
  final _limiteCreditoController = TextEditingController();
  final _diaCorteController = TextEditingController();
  final _diaPagoController = TextEditingController();

  String _colorSeleccionado = 'blue';
  TipoTarjeta _tipoSeleccionado = TipoTarjeta.credito;
  bool _esEdicion = false;

  // Colores disponibles
  final List<Map<String, dynamic>> _coloresDisponibles = [
    {'name': 'blue', 'color': Colors.blue.shade600, 'label': 'Azul'},
    {'name': 'red', 'color': Colors.red.shade600, 'label': 'Rojo'},
    {'name': 'green', 'color': Colors.green.shade600, 'label': 'Verde'},
    {'name': 'purple', 'color': Colors.purple.shade600, 'label': 'Morado'},
    {'name': 'orange', 'color': Colors.orange.shade600, 'label': 'Naranja'},
    {'name': 'pink', 'color': Colors.pink.shade600, 'label': 'Rosa'},
    {'name': 'gold', 'color': Colors.amber.shade700, 'label': 'Dorado'},
    {'name': 'teal', 'color': Colors.teal.shade600, 'label': 'Turquesa'},
  ];

  @override
  void initState() {
    super.initState();
    _finanzasService = FinanzasService();
    _esEdicion = widget.tarjeta != null;

    if (_esEdicion) {
      _cargarDatosTarjeta();
    }
  }

  void _cargarDatosTarjeta() {
    final tarjeta = widget.tarjeta!;
    _nombreController.text = tarjeta.nombre;
    _bancoController.text = tarjeta.banco;
    _limiteCreditoController.text = tarjeta.limiteCredito.toString();
    _diaCorteController.text = tarjeta.diaCorte.toString();
    _diaPagoController.text = tarjeta.diaPago.toString();
    _colorSeleccionado = tarjeta.color;
    _tipoSeleccionado = tarjeta.tipo;
  }

  @override
  void dispose() {
    _nombreController.dispose();
    _bancoController.dispose();
    _limiteCreditoController.dispose();
    _diaCorteController.dispose();
    _diaPagoController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_esEdicion ? 'Editar Tarjeta' : 'Agregar Tarjeta'),
        centerTitle: true,
        actions: [
          if (_esEdicion)
            IconButton(
              icon: const Icon(Icons.delete),
              onPressed: _mostrarDialogoEliminar,
            ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Preview de la tarjeta
              _buildPreviewTarjeta(),
              const SizedBox(height: 24),

              // Información básica
              Card(
                elevation: 2,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Información Básica',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Nombre de la tarjeta
                      TextFormField(
                        controller: _nombreController,
                        decoration: const InputDecoration(
                          labelText: 'Nombre de la tarjeta',
                          hintText: 'Ej: Visa Clásica',
                          prefixIcon: Icon(Icons.credit_card),
                          border: OutlineInputBorder(),
                        ),
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Por favor ingresa el nombre de la tarjeta';
                          }
                          return null;
                        },
                        onChanged: (value) => setState(() {}),
                      ),
                      const SizedBox(height: 16),

                      // Banco
                      TextFormField(
                        controller: _bancoController,
                        decoration: const InputDecoration(
                          labelText: 'Banco o Institución',
                          hintText: 'Ej: Banco Nacional',
                          prefixIcon: Icon(Icons.account_balance),
                          border: OutlineInputBorder(),
                        ),
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Por favor ingresa el banco';
                          }
                          return null;
                        },
                        onChanged: (value) => setState(() {}),
                      ),
                      const SizedBox(height: 16),

                      // Tipo de tarjeta
                      DropdownButtonFormField<TipoTarjeta>(
                        value: _tipoSeleccionado,
                        decoration: const InputDecoration(
                          labelText: 'Tipo de Tarjeta',
                          prefixIcon: Icon(Icons.category),
                          border: OutlineInputBorder(),
                        ),
                        items: TipoTarjeta.values.map((tipo) {
                          return DropdownMenuItem<TipoTarjeta>(
                            value: tipo,
                            child: Text(tipo.descripcion),
                          );
                        }).toList(),
                        onChanged: (value) {
                          setState(() {
                            _tipoSeleccionado = value!;
                          });
                        },
                      ),
                      const SizedBox(height: 16),

                      // Límite de crédito / Saldo disponible
                      TextFormField(
                        controller: _limiteCreditoController,
                        keyboardType: TextInputType.number,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                        ],
                        decoration: InputDecoration(
                          labelText: _tipoSeleccionado == TipoTarjeta.credito
                              ? 'Límite de Crédito'
                              : 'Saldo Inicial',
                          hintText: _tipoSeleccionado == TipoTarjeta.credito
                              ? 'Ej: 50000'
                              : 'Ej: 10000',
                          prefixIcon: Icon(
                            _tipoSeleccionado == TipoTarjeta.credito
                                ? Icons.credit_card
                                : Icons.account_balance_wallet,
                          ),
                          border: const OutlineInputBorder(),
                        ),
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Por favor ingresa el límite de crédito';
                          }
                          final limite = double.tryParse(value);
                          if (limite == null || limite <= 0) {
                            return 'Ingresa un límite válido';
                          }
                          return null;
                        },
                        onChanged: (value) => setState(() {}),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Fechas importantes (solo para tarjetas de crédito)
              if (_tipoSeleccionado == TipoTarjeta.credito)
                Card(
                  elevation: 2,
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Fechas Importantes',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 16),

                        Row(
                          children: [
                            // Día de corte
                            Expanded(
                              child: TextFormField(
                                controller: _diaCorteController,
                                keyboardType: TextInputType.number,
                                inputFormatters: [
                                  FilteringTextInputFormatter.digitsOnly,
                                  LengthLimitingTextInputFormatter(2),
                                ],
                                decoration: const InputDecoration(
                                  labelText: 'Día de Corte',
                                  hintText: '15',
                                  prefixIcon: Icon(Icons.calendar_today),
                                  border: OutlineInputBorder(),
                                ),
                                validator:
                                    _tipoSeleccionado == TipoTarjeta.credito
                                    ? (value) {
                                        if (value == null || value.isEmpty) {
                                          return 'Ingresa el día de corte';
                                        }
                                        final dia = int.tryParse(value);
                                        if (dia == null ||
                                            dia < 1 ||
                                            dia > 31) {
                                          return 'Día inválido (1-31)';
                                        }
                                        return null;
                                      }
                                    : null,
                              ),
                            ),
                            const SizedBox(width: 16),

                            // Día de pago
                            Expanded(
                              child: TextFormField(
                                controller: _diaPagoController,
                                keyboardType: TextInputType.number,
                                inputFormatters: [
                                  FilteringTextInputFormatter.digitsOnly,
                                  LengthLimitingTextInputFormatter(2),
                                ],
                                decoration: const InputDecoration(
                                  labelText: 'Día de Pago',
                                  hintText: '5',
                                  prefixIcon: Icon(Icons.payment),
                                  border: OutlineInputBorder(),
                                ),
                                validator:
                                    _tipoSeleccionado == TipoTarjeta.credito
                                    ? (value) {
                                        if (value == null || value.isEmpty) {
                                          return 'Ingresa el día de pago';
                                        }
                                        final dia = int.tryParse(value);
                                        if (dia == null ||
                                            dia < 1 ||
                                            dia > 31) {
                                          return 'Día inválido (1-31)';
                                        }
                                        return null;
                                      }
                                    : null,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              if (_tipoSeleccionado == TipoTarjeta.credito)
                const SizedBox(height: 16),

              // Selección de color
              Card(
                elevation: 2,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Color de la Tarjeta',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 16),

                      Wrap(
                        spacing: 12,
                        runSpacing: 12,
                        children: _coloresDisponibles.map((colorData) {
                          final isSelected =
                              _colorSeleccionado == colorData['name'];
                          return GestureDetector(
                            onTap: () {
                              setState(() {
                                _colorSeleccionado = colorData['name'];
                              });
                            },
                            child: Container(
                              width: 60,
                              height: 40,
                              decoration: BoxDecoration(
                                color: colorData['color'],
                                borderRadius: BorderRadius.circular(8),
                                border: isSelected
                                    ? Border.all(color: Colors.black, width: 3)
                                    : null,
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.grey.withOpacity(0.3),
                                    blurRadius: 2,
                                    offset: const Offset(0, 1),
                                  ),
                                ],
                              ),
                              child: isSelected
                                  ? const Icon(
                                      Icons.check,
                                      color: Colors.white,
                                      size: 20,
                                    )
                                  : null,
                            ),
                          );
                        }).toList(),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),

              // Botón guardar
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: _guardarTarjeta,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                    foregroundColor: Colors.white,
                  ),
                  child: Text(
                    _esEdicion ? 'Actualizar Tarjeta' : 'Agregar Tarjeta',
                    style: const TextStyle(fontSize: 16),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPreviewTarjeta() {
    final colorData = _coloresDisponibles.firstWhere(
      (c) => c['name'] == _colorSeleccionado,
      orElse: () => _coloresDisponibles.first,
    );

    return Card(
      elevation: 8,
      child: Container(
        height: 200,
        width: double.infinity,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(10),
          gradient: LinearGradient(
            colors: [colorData['color'], colorData['color'].withOpacity(0.8)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _nombreController.text.isEmpty
                          ? 'Nombre de la tarjeta'
                          : _nombreController.text,
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      _bancoController.text.isEmpty
                          ? 'Banco'
                          : _bancoController.text,
                      style: TextStyle(
                        color: Colors.white.withOpacity(0.8),
                        fontSize: 14,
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

            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Límite',
                      style: TextStyle(
                        color: Colors.white.withOpacity(0.7),
                        fontSize: 12,
                      ),
                    ),
                    Text(
                      _limiteCreditoController.text.isEmpty
                          ? '\$0'
                          : '\$${_limiteCreditoController.text}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                if (_diaCorteController.text.isNotEmpty ||
                    _diaPagoController.text.isNotEmpty)
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        'Corte: ${_diaCorteController.text.isEmpty ? "--" : _diaCorteController.text}',
                        style: TextStyle(
                          color: Colors.white.withOpacity(0.8),
                          fontSize: 12,
                        ),
                      ),
                      Text(
                        'Pago: ${_diaPagoController.text.isEmpty ? "--" : _diaPagoController.text}',
                        style: TextStyle(
                          color: Colors.white.withOpacity(0.8),
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _guardarTarjeta() {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    final tarjeta = Tarjeta(
      id: _esEdicion
          ? widget.tarjeta!.id
          : DateTime.now().millisecondsSinceEpoch.toString(),
      nombre: _nombreController.text.trim(),
      banco: _bancoController.text.trim(),
      tipo: _tipoSeleccionado,
      limiteCredito: double.parse(_limiteCreditoController.text),
      diaCorte: _tipoSeleccionado == TipoTarjeta.credito
          ? int.parse(_diaCorteController.text)
          : 1,
      diaPago: _tipoSeleccionado == TipoTarjeta.credito
          ? int.parse(_diaPagoController.text)
          : 1,
      color: _colorSeleccionado,
      saldoActual: _esEdicion ? widget.tarjeta!.saldoActual : 0.0,
    );

    try {
      if (_esEdicion) {
        _finanzasService.actualizarTarjeta(tarjeta);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Tarjeta actualizada correctamente'),
            backgroundColor: Colors.green,
          ),
        );
      } else {
        _finanzasService.agregarTarjeta(tarjeta);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Tarjeta agregada correctamente'),
            backgroundColor: Colors.green,
          ),
        );
      }

      Navigator.pop(context, true);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error al guardar la tarjeta: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  void _mostrarDialogoEliminar() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Eliminar Tarjeta'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('¿Estás seguro de que deseas eliminar esta tarjeta?'),
              const SizedBox(height: 8),
              const Text(
                'Esta acción eliminará:',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              const Text('• La tarjeta'),
              const Text('• Todos los gastos asociados'),
              const SizedBox(height: 8),
              const Text(
                'Esta acción no se puede deshacer.',
                style: TextStyle(
                  color: Colors.red,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancelar'),
            ),
            ElevatedButton(
              onPressed: () {
                _finanzasService.eliminarTarjeta(widget.tarjeta!.id);
                Navigator.pop(context); // Cerrar dialog
                Navigator.pop(context, true); // Cerrar pantalla
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Tarjeta eliminada correctamente'),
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
