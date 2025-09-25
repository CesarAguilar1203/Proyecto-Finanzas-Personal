import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/gasto.dart';
import '../models/tarjeta.dart';
import '../services/finanzas_service.dart';

class AgregarGastoScreen extends StatefulWidget {
  final Gasto? gasto; // null = agregar nuevo, != null = editar existente
  final String? tarjetaIdPredeterminada;

  const AgregarGastoScreen({
    super.key,
    this.gasto,
    this.tarjetaIdPredeterminada,
  });

  @override
  State<AgregarGastoScreen> createState() => _AgregarGastoScreenState();
}

class _AgregarGastoScreenState extends State<AgregarGastoScreen> {
  final _formKey = GlobalKey<FormState>();
  late FinanzasService _finanzasService;

  // Controladores de texto
  final _descripcionController = TextEditingController();
  final _montoController = TextEditingController();
  final _notasController = TextEditingController();
  final _numeroCuotasController = TextEditingController();
  final _cuotaActualController = TextEditingController();

  CategoriaGasto _categoriaSeleccionada = CategoriaGasto.otros;
  String? _tarjetaSeleccionada;
  DateTime _fechaSeleccionada = DateTime.now();
  bool _esPagoEnCuotas = false;
  bool _esEdicion = false;

  @override
  void initState() {
    super.initState();
    _finanzasService = FinanzasService();
    _esEdicion = widget.gasto != null;

    // Preseleccionar tarjeta si se proporciona
    if (widget.tarjetaIdPredeterminada != null) {
      _tarjetaSeleccionada = widget.tarjetaIdPredeterminada;
    }

    if (_esEdicion) {
      _cargarDatosGasto();
    }
  }

  void _cargarDatosGasto() {
    final gasto = widget.gasto!;
    _descripcionController.text = gasto.descripcion;
    _montoController.text = gasto.monto.toString();
    _notasController.text = gasto.notas ?? '';
    _categoriaSeleccionada = gasto.categoria;
    _tarjetaSeleccionada = gasto.tarjetaId;
    _fechaSeleccionada = gasto.fecha;
    _esPagoEnCuotas = gasto.esPagoEnCuotas;
    if (gasto.numeroCuotas != null) {
      _numeroCuotasController.text = gasto.numeroCuotas.toString();
    }
    if (gasto.cuotaActual != null) {
      _cuotaActualController.text = gasto.cuotaActual.toString();
    }
  }

  @override
  void dispose() {
    _descripcionController.dispose();
    _montoController.dispose();
    _notasController.dispose();
    _numeroCuotasController.dispose();
    _cuotaActualController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tarjetas = _finanzasService.tarjetas;

    if (tarjetas.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: const Text('Agregar Gasto'), centerTitle: true),
        body: const Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.credit_card_off, size: 100, color: Colors.grey),
              SizedBox(height: 16),
              Text(
                'No tienes tarjetas registradas',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w500),
              ),
              SizedBox(height: 8),
              Text(
                'Agrega una tarjeta primero para registrar gastos',
                style: TextStyle(fontSize: 14, color: Colors.grey),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      );
    }

    // Establecer tarjeta por defecto si no hay una seleccionada
    if (_tarjetaSeleccionada == null && tarjetas.isNotEmpty) {
      _tarjetaSeleccionada = tarjetas.first.id;
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(_esEdicion ? 'Editar Gasto' : 'Agregar Gasto'),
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
              // Preview del gasto
              _buildPreviewGasto(),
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

                      // Descripción
                      TextFormField(
                        controller: _descripcionController,
                        decoration: const InputDecoration(
                          labelText: 'Descripción',
                          hintText: 'Ej: Supermercado Walmart',
                          prefixIcon: Icon(Icons.description),
                          border: OutlineInputBorder(),
                        ),
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Por favor ingresa una descripción';
                          }
                          return null;
                        },
                        onChanged: (value) => setState(() {}),
                      ),
                      const SizedBox(height: 16),

                      // Monto
                      TextFormField(
                        controller: _montoController,
                        keyboardType: TextInputType.number,
                        inputFormatters: [
                          FilteringTextInputFormatter.allow(
                            RegExp(r'^\d*\.?\d{0,2}'),
                          ),
                        ],
                        decoration: const InputDecoration(
                          labelText: 'Monto',
                          hintText: 'Ej: 1500.00',
                          prefixIcon: Icon(Icons.attach_money),
                          border: OutlineInputBorder(),
                        ),
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Por favor ingresa el monto';
                          }
                          final monto = double.tryParse(value);
                          if (monto == null || monto <= 0) {
                            return 'Ingresa un monto válido';
                          }
                          return null;
                        },
                        onChanged: (value) => setState(() {}),
                      ),
                      const SizedBox(height: 16),

                      // Fecha
                      InkWell(
                        onTap: _seleccionarFecha,
                        child: InputDecorator(
                          decoration: const InputDecoration(
                            labelText: 'Fecha',
                            prefixIcon: Icon(Icons.calendar_today),
                            border: OutlineInputBorder(),
                          ),
                          child: Text(
                            '${_fechaSeleccionada.day}/${_fechaSeleccionada.month}/${_fechaSeleccionada.year}',
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Categorización
              Card(
                elevation: 2,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Categorización',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Categoría
                      const Text(
                        'Categoría',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: CategoriaGasto.values.map((categoria) {
                          final isSelected =
                              _categoriaSeleccionada == categoria;
                          return FilterChip(
                            label: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(categoria.icono),
                                const SizedBox(width: 4),
                                Text(categoria.nombre),
                              ],
                            ),
                            selected: isSelected,
                            onSelected: (selected) {
                              setState(() {
                                _categoriaSeleccionada = categoria;
                              });
                            },
                          );
                        }).toList(),
                      ),
                      const SizedBox(height: 16),

                      // Tarjeta
                      DropdownButtonFormField<String>(
                        value: _tarjetaSeleccionada,
                        decoration: const InputDecoration(
                          labelText: 'Tarjeta',
                          prefixIcon: Icon(Icons.credit_card),
                          border: OutlineInputBorder(),
                        ),
                        items: tarjetas.map((tarjeta) {
                          return DropdownMenuItem(
                            value: tarjeta.id,
                            child: Text(
                              '${tarjeta.nombre} - ${tarjeta.banco}',
                              overflow: TextOverflow.ellipsis,
                            ),
                          );
                        }).toList(),
                        onChanged: (value) {
                          setState(() {
                            _tarjetaSeleccionada = value;
                          });
                        },
                        validator: (value) {
                          if (value == null) {
                            return 'Por favor selecciona una tarjeta';
                          }
                          return null;
                        },
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Opciones adicionales
              Card(
                elevation: 2,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Opciones Adicionales',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Pago en cuotas
                      SwitchListTile(
                        title: const Text('Pago en cuotas'),
                        subtitle: const Text('¿Es un pago fraccionado?'),
                        value: _esPagoEnCuotas,
                        onChanged: (value) {
                          setState(() {
                            _esPagoEnCuotas = value;
                            if (!value) {
                              _numeroCuotasController.clear();
                              _cuotaActualController.clear();
                            }
                          });
                        },
                        contentPadding: EdgeInsets.zero,
                      ),

                      if (_esPagoEnCuotas) ...[
                        const SizedBox(height: 16),
                        Row(
                          children: [
                            Expanded(
                              child: TextFormField(
                                controller: _cuotaActualController,
                                keyboardType: TextInputType.number,
                                inputFormatters: [
                                  FilteringTextInputFormatter.digitsOnly,
                                ],
                                decoration: const InputDecoration(
                                  labelText: 'Cuota Actual',
                                  hintText: '1',
                                  border: OutlineInputBorder(),
                                ),
                                validator: _esPagoEnCuotas
                                    ? (value) {
                                        if (value == null || value.isEmpty) {
                                          return 'Requerido';
                                        }
                                        final cuota = int.tryParse(value);
                                        if (cuota == null || cuota <= 0) {
                                          return 'Inválido';
                                        }
                                        return null;
                                      }
                                    : null,
                              ),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: TextFormField(
                                controller: _numeroCuotasController,
                                keyboardType: TextInputType.number,
                                inputFormatters: [
                                  FilteringTextInputFormatter.digitsOnly,
                                ],
                                decoration: const InputDecoration(
                                  labelText: 'Total Cuotas',
                                  hintText: '12',
                                  border: OutlineInputBorder(),
                                ),
                                validator: _esPagoEnCuotas
                                    ? (value) {
                                        if (value == null || value.isEmpty) {
                                          return 'Requerido';
                                        }
                                        final total = int.tryParse(value);
                                        if (total == null || total <= 0) {
                                          return 'Inválido';
                                        }

                                        final actual = int.tryParse(
                                          _cuotaActualController.text,
                                        );
                                        if (actual != null && actual > total) {
                                          return 'Mayor al total';
                                        }

                                        return null;
                                      }
                                    : null,
                              ),
                            ),
                          ],
                        ),
                      ],

                      const SizedBox(height: 16),

                      // Notas
                      TextFormField(
                        controller: _notasController,
                        maxLines: 3,
                        decoration: const InputDecoration(
                          labelText: 'Notas (opcional)',
                          hintText: 'Información adicional sobre el gasto...',
                          alignLabelWithHint: true,
                          border: OutlineInputBorder(),
                        ),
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
                  onPressed: _guardarGasto,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                    foregroundColor: Colors.white,
                  ),
                  child: Text(
                    _esEdicion ? 'Actualizar Gasto' : 'Agregar Gasto',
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

  Widget _buildPreviewGasto() {
    final tarjeta = _tarjetaSeleccionada != null
        ? _finanzasService.obtenerTarjeta(_tarjetaSeleccionada!)
        : null;

    final monto = double.tryParse(_montoController.text) ?? 0.0;
    final descripcion = _descripcionController.text.isEmpty
        ? 'Descripción del gasto'
        : _descripcionController.text;

    return Card(
      elevation: 4,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(10),
          gradient: LinearGradient(
            colors: [
              _getCategoryColor(_categoriaSeleccionada).withOpacity(0.1),
              _getCategoryColor(_categoriaSeleccionada).withOpacity(0.05),
            ],
          ),
        ),
        child: Row(
          children: [
            // Icono de categoría
            Container(
              width: 60,
              height: 60,
              decoration: BoxDecoration(
                color: _getCategoryColor(
                  _categoriaSeleccionada,
                ).withOpacity(0.2),
                borderRadius: BorderRadius.circular(30),
              ),
              child: Center(
                child: Text(
                  _categoriaSeleccionada.icono,
                  style: const TextStyle(fontSize: 24),
                ),
              ),
            ),
            const SizedBox(width: 16),

            // Información
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    descripcion,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    _categoriaSeleccionada.nombre,
                    style: TextStyle(
                      fontSize: 14,
                      color: _getCategoryColor(_categoriaSeleccionada),
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  if (tarjeta != null) ...[
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Container(
                          width: 8,
                          height: 8,
                          decoration: BoxDecoration(
                            color: _getColorFromString(tarjeta.color),
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 4),
                        Text(
                          tarjeta.nombre,
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey.shade600,
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),

            // Monto
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  '\$${monto.toStringAsFixed(0)}',
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Colors.red,
                  ),
                ),
                Text(
                  '${_fechaSeleccionada.day}/${_fechaSeleccionada.month}/${_fechaSeleccionada.year}',
                  style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                ),
                if (_esPagoEnCuotas &&
                    _numeroCuotasController.text.isNotEmpty) ...[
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
                      '${_cuotaActualController.text}/${_numeroCuotasController.text}',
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
    );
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

  void _seleccionarFecha() async {
    final fecha = await showDatePicker(
      context: context,
      initialDate: _fechaSeleccionada,
      firstDate: DateTime.now().subtract(const Duration(days: 365 * 2)),
      lastDate: DateTime.now(),
    );

    if (fecha != null) {
      setState(() {
        _fechaSeleccionada = fecha;
      });
    }
  }

  void _guardarGasto() {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    final gasto = Gasto(
      id: _esEdicion
          ? widget.gasto!.id
          : DateTime.now().millisecondsSinceEpoch.toString(),
      descripcion: _descripcionController.text.trim(),
      monto: double.parse(_montoController.text),
      categoria: _categoriaSeleccionada,
      tarjetaId: _tarjetaSeleccionada!,
      fecha: _fechaSeleccionada,
      notas: _notasController.text.trim().isEmpty
          ? null
          : _notasController.text.trim(),
      esPagoEnCuotas: _esPagoEnCuotas,
      numeroCuotas: _esPagoEnCuotas
          ? int.parse(_numeroCuotasController.text)
          : null,
      cuotaActual: _esPagoEnCuotas
          ? int.parse(_cuotaActualController.text)
          : null,
    );

    try {
      if (_esEdicion) {
        // Actualizar gasto existente
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Funcionalidad de edición en desarrollo'),
            backgroundColor: Colors.orange,
          ),
        );
      } else {
        _finanzasService.agregarGasto(gasto);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Gasto agregado correctamente'),
            backgroundColor: Colors.green,
          ),
        );
      }

      Navigator.pop(context, true);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error al guardar el gasto: $e'),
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
          title: const Text('Eliminar Gasto'),
          content: const Text(
            '¿Estás seguro de que deseas eliminar este gasto?\n\nEsta acción no se puede deshacer.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancelar'),
            ),
            ElevatedButton(
              onPressed: () {
                _finanzasService.eliminarGasto(widget.gasto!.id);
                Navigator.pop(context); // Cerrar dialog
                Navigator.pop(context, true); // Cerrar pantalla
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
