import 'package:flutter/material.dart';
import '../models/recordatorio.dart';
import '../models/tarjeta.dart';
import '../services/finanzas_service.dart';

class AgregarRecordatorioScreen extends StatefulWidget {
  final Recordatorio? recordatorio;

  const AgregarRecordatorioScreen({super.key, this.recordatorio});

  @override
  State<AgregarRecordatorioScreen> createState() =>
      _AgregarRecordatorioScreenState();
}

class _AgregarRecordatorioScreenState extends State<AgregarRecordatorioScreen> {
  final _formKey = GlobalKey<FormState>();
  final FinanzasService _service = FinanzasService(); // Usar la instancia singleton

  late TextEditingController _tituloController;
  late TextEditingController _descripcionController;

  TipoRecordatorio _tipoSeleccionado = TipoRecordatorio.personalizado;
  PrioridadRecordatorio _prioridadSeleccionada = PrioridadRecordatorio.media;
  String? _tarjetaSeleccionada;
  DateTime _fechaVencimiento = DateTime.now().add(const Duration(days: 1));
  bool _esRecurrente = false;
  bool _esEdicion = false;

  @override
  void initState() {
    super.initState();
    _esEdicion = widget.recordatorio != null;

    _tituloController = TextEditingController(
      text: _esEdicion ? widget.recordatorio!.titulo : '',
    );
    _descripcionController = TextEditingController(
      text: _esEdicion ? widget.recordatorio!.descripcion : '',
    );

    if (_esEdicion) {
      _tipoSeleccionado = widget.recordatorio!.tipo;
      _prioridadSeleccionada = widget.recordatorio!.prioridad;
      _fechaVencimiento = widget.recordatorio!.fechaVencimiento;
      _esRecurrente = widget.recordatorio!.esRecurrente;
      _tarjetaSeleccionada = widget.recordatorio!.tarjetaId;
    }
  }

  @override
  void dispose() {
    _tituloController.dispose();
    _descripcionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_esEdicion ? 'Editar Recordatorio' : 'Nuevo Recordatorio'),
        backgroundColor: Colors.purple.shade700,
        foregroundColor: Colors.white,
      ),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                _buildSeccionInformacionBasica(),
                const SizedBox(height: 24),
                _buildSeccionTipoYPrioridad(),
                const SizedBox(height: 24),
                _buildSeccionFechaYOpciones(),
                const SizedBox(height: 32),
                _buildBotonesAccion(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSeccionInformacionBasica() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Información Básica',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _tituloController,
              decoration: const InputDecoration(
                labelText: 'Título del recordatorio',
                hintText: 'Ej: Pago tarjeta Visa',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.title),
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Por favor ingresa un título';
                }
                if (value.trim().length < 3) {
                  return 'El título debe tener al menos 3 caracteres';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _descripcionController,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: 'Descripción',
                hintText: 'Detalles adicionales del recordatorio',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.description),
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Por favor ingresa una descripción';
                }
                return null;
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSeccionTipoYPrioridad() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Tipo y Prioridad',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<TipoRecordatorio>(
              value: _tipoSeleccionado,
              decoration: const InputDecoration(
                labelText: 'Tipo de recordatorio',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.category),
              ),
              items: TipoRecordatorio.values.map((tipo) {
                return DropdownMenuItem<TipoRecordatorio>(
                  value: tipo,
                  child: Text(tipo.nombre),
                );
              }).toList(),
              onChanged: (value) {
                setState(() {
                  _tipoSeleccionado = value!;
                  if (value != TipoRecordatorio.pagoTarjeta) {
                    _tarjetaSeleccionada = null;
                  }
                });
              },
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<PrioridadRecordatorio>(
              value: _prioridadSeleccionada,
              decoration: const InputDecoration(
                labelText: 'Prioridad',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.priority_high),
              ),
              items: PrioridadRecordatorio.values.map((prioridad) {
                return DropdownMenuItem<PrioridadRecordatorio>(
                  value: prioridad,
                  child: Text(prioridad.nombre),
                );
              }).toList(),
              onChanged: (value) {
                setState(() {
                  _prioridadSeleccionada = value!;
                });
              },
            ),
            const SizedBox(height: 16),
            if (_tipoSeleccionado == TipoRecordatorio.pagoTarjeta)
              DropdownButtonFormField<String>(
                value: _tarjetaSeleccionada,
                decoration: const InputDecoration(
                  labelText: 'Tarjeta asociada',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.credit_card),
                ),
                items: _service.tarjetas.map((tarjeta) {
                  return DropdownMenuItem<String>(
                    value: tarjeta.id,
                    child: Text(tarjeta.nombre),
                  );
                }).toList(),
                onChanged: (value) {
                  setState(() {
                    _tarjetaSeleccionada = value;
                  });
                },
                validator: (value) {
                  if (_tipoSeleccionado == TipoRecordatorio.pagoTarjeta &&
                      value == null) {
                    return 'Por favor selecciona una tarjeta';
                  }
                  return null;
                },
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildSeccionFechaYOpciones() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Fecha y Opciones',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            InkWell(
              onTap: _seleccionarFecha,
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.grey),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.calendar_today),
                    const SizedBox(width: 12),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Fecha de vencimiento',
                          style: TextStyle(fontSize: 12, color: Colors.grey),
                        ),
                        Text(
                          '${_fechaVencimiento.day}/${_fechaVencimiento.month}/${_fechaVencimiento.year}',
                          style: const TextStyle(fontSize: 16),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Checkbox(
                  value: _esRecurrente,
                  onChanged: (value) {
                    setState(() {
                      _esRecurrente = value ?? false;
                    });
                  },
                ),
                const Text('Recordatorio recurrente'),
              ],
            ),
            if (_esRecurrente)
              Container(
                padding: const EdgeInsets.all(12),
                margin: const EdgeInsets.only(top: 8),
                decoration: BoxDecoration(
                  color: Colors.blue.shade50,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.blue.shade200),
                ),
                child: const Text(
                  'ℹ️ Este recordatorio se repetirá automáticamente según el tipo seleccionado.',
                  style: TextStyle(fontSize: 12),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildBotonesAccion() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ElevatedButton(
            onPressed: _guardarRecordatorio,
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.purple.shade700,
              foregroundColor: Colors.white,
              minimumSize: const Size(double.infinity, 50),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(25),
              ),
            ),
            child: Text(
              _esEdicion ? 'Actualizar Recordatorio' : 'Crear Recordatorio',
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
          ),
          const SizedBox(height: 12),
          OutlinedButton(
            onPressed: () => Navigator.pop(context),
            style: OutlinedButton.styleFrom(
              foregroundColor: Colors.purple.shade700,
              side: BorderSide(color: Colors.purple.shade700),
              minimumSize: const Size(double.infinity, 50),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(25),
              ),
            ),
            child: const Text('Cancelar', style: TextStyle(fontSize: 16)),
          ),
        ],
      ),
    );
  }

  Future<void> _seleccionarFecha() async {
    final DateTime? fecha = await showDatePicker(
      context: context,
      initialDate: _fechaVencimiento,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );

    if (fecha != null) {
      setState(() {
        _fechaVencimiento = fecha;
      });
    }
  }

  void _guardarRecordatorio() async {
    if (!_formKey.currentState!.validate()) return;

    try {
      if (_esEdicion) {
        // Editar recordatorio existente
        Recordatorio recordatorioActualizado = widget.recordatorio!.copyWith(
          titulo: _tituloController.text.trim(),
          descripcion: _descripcionController.text.trim(),
          tipo: _tipoSeleccionado,
          prioridad: _prioridadSeleccionada,
          fechaVencimiento: _fechaVencimiento,
          esRecurrente: _esRecurrente,
          tarjetaId: _tarjetaSeleccionada,
        );

        await _service.actualizarRecordatorio(recordatorioActualizado);

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Recordatorio actualizado exitosamente'),
            backgroundColor: Colors.green,
          ),
        );
        
        Navigator.pop(context, true); // Retornar true para indicar éxito
      } else {
        // Crear nuevo recordatorio
        Recordatorio nuevoRecordatorio = Recordatorio(
          id: DateTime.now().millisecondsSinceEpoch.toString(),
          titulo: _tituloController.text.trim(),
          descripcion: _descripcionController.text.trim(),
          tipo: _tipoSeleccionado,
          fechaVencimiento: _fechaVencimiento,
          esRecurrente: _esRecurrente,
          completado: false,
          prioridad: _prioridadSeleccionada,
          tarjetaId: _tarjetaSeleccionada,
        );

        await _service.agregarRecordatorio(nuevoRecordatorio);

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Recordatorio creado exitosamente'),
            backgroundColor: Colors.green,
          ),
        );
        
        Navigator.pop(context, true); // Retornar true para indicar éxito
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error al guardar el recordatorio: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }
}
