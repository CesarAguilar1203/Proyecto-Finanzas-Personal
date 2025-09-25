import 'package:flutter/material.dart';
import '../models/recordatorio.dart';
import '../services/finanzas_service.dart';
import 'agregar_recordatorio_screen.dart';

class RecordatoriosScreen extends StatefulWidget {
  const RecordatoriosScreen({super.key});

  @override
  State<RecordatoriosScreen> createState() => _RecordatoriosScreenState();
}

class _RecordatoriosScreenState extends State<RecordatoriosScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final FinanzasService _service =
      FinanzasService(); // Usar la instancia singleton

  @override
  void initState() {
    super.initState();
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
        title: const Text('Recordatorios'),
        backgroundColor: Colors.purple.shade700,
        foregroundColor: Colors.white,
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(text: 'Pendientes'),
            Tab(text: 'Completados'),
            Tab(text: 'Todos'),
          ],
          indicatorColor: Colors.white,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white70,
        ),
      ),
      body: FutureBuilder(
        future: _service.ensureInitialized(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.error_outline,
                    size: 80,
                    color: Colors.red.shade300,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Error al cargar recordatorios',
                    style: TextStyle(fontSize: 18, color: Colors.red.shade600),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '${snapshot.error}',
                    style: const TextStyle(color: Colors.grey),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            );
          }

          return TabBarView(
            controller: _tabController,
            children: [
              _buildRecordatoriosPendientes(),
              _buildRecordatoriosCompletados(),
              _buildTodosRecordatorios(),
            ],
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _agregarRecordatorio(),
        backgroundColor: Colors.purple.shade700,
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }

  Widget _buildRecordatoriosPendientes() {
    List<Recordatorio> recordatoriosPendientes = _service.recordatorios
        .where((r) => !r.completado && r.debeNotificar)
        .toList();

    recordatoriosPendientes.sort(
      (a, b) => a.fechaVencimiento.compareTo(b.fechaVencimiento),
    );

    if (recordatoriosPendientes.isEmpty) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.check_circle_outline, size: 80, color: Colors.grey),
            SizedBox(height: 16),
            Text(
              '¡No hay recordatorios pendientes!',
              style: TextStyle(fontSize: 18, color: Colors.grey),
            ),
            SizedBox(height: 8),
            Text(
              'Todos tus recordatorios están al día',
              style: TextStyle(color: Colors.grey),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: recordatoriosPendientes.length,
      itemBuilder: (context, index) {
        Recordatorio recordatorio = recordatoriosPendientes[index];
        return _buildRecordatorioCard(recordatorio, false);
      },
    );
  }

  Widget _buildRecordatoriosCompletados() {
    List<Recordatorio> recordatoriosCompletados = _service.recordatorios
        .where((r) => r.completado)
        .toList();

    recordatoriosCompletados.sort(
      (a, b) => b.fechaVencimiento.compareTo(a.fechaVencimiento),
    );

    if (recordatoriosCompletados.isEmpty) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.assignment_turned_in, size: 80, color: Colors.grey),
            SizedBox(height: 16),
            Text(
              'Sin recordatorios completados',
              style: TextStyle(fontSize: 18, color: Colors.grey),
            ),
            SizedBox(height: 8),
            Text(
              'Los recordatorios completados aparecerán aquí',
              style: TextStyle(color: Colors.grey),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: recordatoriosCompletados.length,
      itemBuilder: (context, index) {
        Recordatorio recordatorio = recordatoriosCompletados[index];
        return _buildRecordatorioCard(recordatorio, true);
      },
    );
  }

  Widget _buildTodosRecordatorios() {
    List<Recordatorio> todosRecordatorios = _service.recordatorios.toList();
    todosRecordatorios.sort(
      (a, b) => a.fechaVencimiento.compareTo(b.fechaVencimiento),
    );

    if (todosRecordatorios.isEmpty) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.event_note, size: 80, color: Colors.grey),
            SizedBox(height: 16),
            Text(
              'No hay recordatorios',
              style: TextStyle(fontSize: 18, color: Colors.grey),
            ),
            SizedBox(height: 8),
            Text(
              'Agrega un recordatorio para comenzar',
              style: TextStyle(color: Colors.grey),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: todosRecordatorios.length,
      itemBuilder: (context, index) {
        Recordatorio recordatorio = todosRecordatorios[index];
        return _buildRecordatorioCard(recordatorio, recordatorio.completado);
      },
    );
  }

  Widget _buildRecordatorioCard(Recordatorio recordatorio, bool esCompletado) {
    DateTime ahora = DateTime.now();
    int diasParaVencimiento = recordatorio.fechaVencimiento
        .difference(ahora)
        .inDays;
    bool esUrgente = diasParaVencimiento <= 1 && diasParaVencimiento >= 0;
    bool estaVencido = diasParaVencimiento < 0;

    Color colorBorde = Colors.grey;
    Color colorTitulo = Colors.black;

    if (esCompletado) {
      colorBorde = Colors.green;
      colorTitulo = Colors.grey;
    } else if (estaVencido) {
      colorBorde = Colors.red;
      colorTitulo = Colors.red;
    } else if (esUrgente) {
      colorBorde = Colors.orange;
      colorTitulo = Colors.orange.shade700;
    }

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8),
        side: BorderSide(color: colorBorde, width: 2),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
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
                        recordatorio.titulo,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: colorTitulo,
                          decoration: esCompletado
                              ? TextDecoration.lineThrough
                              : null,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        recordatorio.descripcion,
                        style: TextStyle(
                          fontSize: 14,
                          color: esCompletado ? Colors.grey : Colors.grey[600],
                        ),
                      ),
                    ],
                  ),
                ),
                Row(
                  children: [
                    _buildPrioridadChip(recordatorio.prioridad),
                    const SizedBox(width: 8),
                    IconButton(
                      icon: const Icon(Icons.more_vert),
                      onPressed: () =>
                          _mostrarOpcionesRecordatorio(recordatorio),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Icon(
                  _getIconoTipo(recordatorio.tipo),
                  size: 20,
                  color: Colors.grey[600],
                ),
                const SizedBox(width: 8),
                Text(
                  recordatorio.tipo.nombre,
                  style: TextStyle(fontSize: 13, color: Colors.grey[600]),
                ),
                const Spacer(),
                Icon(Icons.calendar_today, size: 16, color: Colors.grey[600]),
                const SizedBox(width: 4),
                Text(
                  '${recordatorio.fechaVencimiento.day}/${recordatorio.fechaVencimiento.month}/${recordatorio.fechaVencimiento.year}',
                  style: TextStyle(fontSize: 13, color: Colors.grey[600]),
                ),
              ],
            ),
            if (!esCompletado && (esUrgente || estaVencido))
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: estaVencido
                        ? Colors.red.shade100
                        : Colors.orange.shade100,
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(
                    estaVencido
                        ? 'Vencido (${-diasParaVencimiento} días)'
                        : esUrgente
                        ? diasParaVencimiento == 0
                              ? '¡Vence hoy!'
                              : 'Vence mañana'
                        : '',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: estaVencido
                          ? Colors.red.shade700
                          : Colors.orange.shade700,
                    ),
                  ),
                ),
              ),
            if (!esCompletado)
              Padding(
                padding: const EdgeInsets.only(top: 12),
                child: Row(
                  children: [
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: () => _marcarComoCompletado(recordatorio),
                        icon: const Icon(Icons.check, size: 18),
                        label: const Text('Completar'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.green,
                          foregroundColor: Colors.white,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () => _editarRecordatorio(recordatorio),
                        icon: const Icon(Icons.edit, size: 18),
                        label: const Text('Editar'),
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildPrioridadChip(PrioridadRecordatorio prioridad) {
    MaterialColor color;
    switch (prioridad) {
      case PrioridadRecordatorio.alta:
        color = Colors.red;
        break;
      case PrioridadRecordatorio.media:
        color = Colors.orange;
        break;
      case PrioridadRecordatorio.baja:
        color = Colors.green;
        break;
      case PrioridadRecordatorio.urgente:
        color = Colors.purple;
        break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color[100],
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        prioridad.nombre,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.bold,
          color: color[700],
        ),
      ),
    );
  }

  IconData _getIconoTipo(TipoRecordatorio tipo) {
    switch (tipo) {
      case TipoRecordatorio.pagoTarjeta:
        return Icons.credit_card;
      case TipoRecordatorio.corTarjeta:
        return Icons.content_cut;
      case TipoRecordatorio.pagoDeuda:
        return Icons.money_off;
      case TipoRecordatorio.limiteCredito:
        return Icons.warning;
      case TipoRecordatorio.personalizado:
        return Icons.note;
    }
  }

  void _agregarRecordatorio() async {
    final resultado = await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => const AgregarRecordatorioScreen(),
      ),
    );

    // Refrescar la pantalla si se agregó un recordatorio
    if (resultado == true || mounted) {
      await _service
          .ensureInitialized(); // Asegurar que los datos están actualizados
      setState(() {}); // Refrescar la UI
    }
  }

  void _mostrarOpcionesRecordatorio(Recordatorio recordatorio) {
    showModalBottomSheet(
      context: context,
      builder: (context) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (!recordatorio.completado)
            ListTile(
              leading: const Icon(Icons.check),
              title: const Text('Marcar como completado'),
              onTap: () {
                Navigator.pop(context);
                _marcarComoCompletado(recordatorio);
              },
            ),
          ListTile(
            leading: const Icon(Icons.edit),
            title: const Text('Editar'),
            onTap: () {
              Navigator.pop(context);
              _editarRecordatorio(recordatorio);
            },
          ),
          ListTile(
            leading: const Icon(Icons.info),
            title: const Text('Ver detalles'),
            onTap: () {
              Navigator.pop(context);
              _verDetalles(recordatorio);
            },
          ),
          ListTile(
            leading: const Icon(Icons.delete, color: Colors.red),
            title: const Text('Eliminar', style: TextStyle(color: Colors.red)),
            onTap: () {
              Navigator.pop(context);
              _eliminarRecordatorio(recordatorio);
            },
          ),
        ],
      ),
    );
  }

  void _marcarComoCompletado(Recordatorio recordatorio) {
    Recordatorio recordatorioActualizado = recordatorio.copyWith(
      completado: true,
    );
    _service.actualizarRecordatorio(recordatorioActualizado);
    setState(() {});
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Recordatorio marcado como completado'),
        backgroundColor: Colors.green,
      ),
    );
  }

  void _editarRecordatorio(Recordatorio recordatorio) {
    Navigator.of(context)
        .push(
          MaterialPageRoute(
            builder: (context) =>
                AgregarRecordatorioScreen(recordatorio: recordatorio),
          ),
        )
        .then((_) => setState(() {}));
  }

  void _verDetalles(Recordatorio recordatorio) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(recordatorio.titulo),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildDetalleItem('Descripción', recordatorio.descripcion),
              _buildDetalleItem('Tipo', recordatorio.tipo.nombre),
              _buildDetalleItem('Prioridad', recordatorio.prioridad.nombre),
              _buildDetalleItem(
                'Fecha de vencimiento',
                '${recordatorio.fechaVencimiento.day}/${recordatorio.fechaVencimiento.month}/${recordatorio.fechaVencimiento.year}',
              ),
              _buildDetalleItem(
                'Estado',
                recordatorio.completado ? 'Completado' : 'Pendiente',
              ),
              _buildDetalleItem(
                'Recurrente',
                recordatorio.esRecurrente ? 'Sí' : 'No',
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cerrar'),
          ),
        ],
      ),
    );
  }

  Widget _buildDetalleItem(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('$label: ', style: const TextStyle(fontWeight: FontWeight.bold)),
          Expanded(child: Text(value)),
        ],
      ),
    );
  }

  void _eliminarRecordatorio(Recordatorio recordatorio) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Eliminar Recordatorio'),
        content: const Text(
          '¿Estás seguro de que quieres eliminar este recordatorio?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () {
              _service.eliminarRecordatorio(recordatorio.id);
              Navigator.pop(context);
              setState(() {});
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Recordatorio eliminado exitosamente'),
                ),
              );
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text(
              'Eliminar',
              style: TextStyle(color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }
}
