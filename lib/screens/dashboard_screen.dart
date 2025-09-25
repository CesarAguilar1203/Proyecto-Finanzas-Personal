import 'package:flutter/material.dart';
import '../services/finanzas_service.dart';
import 'tarjetas_screen.dart';
import 'gastos_screen.dart';
import 'pagos_screen.dart';
import 'recordatorios_screen.dart';
import 'configuraciones_screen.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final FinanzasService _finanzasService = FinanzasService();

  @override
  void initState() {
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Mis Finanzas'),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const ConfiguracionesScreen(),
                ),
              );
            },
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          setState(() {});
        },
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Resumen financiero
              Card(
                elevation: 4,
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(10),
                    gradient: const LinearGradient(
                      colors: [Colors.green, Colors.lightGreen],
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Resumen General',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          _buildSummaryItem(
                            'Dinero Débito',
                            '\$${_finanzasService.dineroDisponibleDebito.toStringAsFixed(0)}',
                            Colors.green.shade200,
                          ),
                          _buildSummaryItem(
                            'Deuda Crédito',
                            '\$${_finanzasService.deudaTotalCredito.toStringAsFixed(0)}',
                            Colors.red.shade200,
                          ),
                          _buildSummaryItem(
                            'Disponible Crédito',
                            '\$${_finanzasService.disponibleTotalCredito.toStringAsFixed(0)}',
                            Colors.yellow.shade200,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),

              // Alertas importantes
              if (_tieneAlertas()) ...[
                Card(
                  elevation: 2,
                  color: Colors.orange.shade50,
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(
                              Icons.warning_amber,
                              color: Colors.orange.shade700,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              'Alertas Importantes',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: Colors.orange.shade700,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        ..._construirAlertas(),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 20),
              ],

              // Estadísticas del mes
              Card(
                elevation: 2,
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Este Mes',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: _buildStatItem(
                              'Gastos',
                              '\$${_finanzasService.gastosTotalMesActual.toStringAsFixed(0)}',
                              Icons.trending_up,
                              Colors.red.shade600,
                            ),
                          ),
                          Expanded(
                            child: _buildStatItem(
                              'Tarjetas',
                              '${_finanzasService.tarjetas.length}',
                              Icons.credit_card,
                              Colors.blue.shade600,
                            ),
                          ),
                          Expanded(
                            child: _buildStatItem(
                              'Recordatorios',
                              '${_finanzasService.obtenerRecordatoriosPendientes().length}',
                              Icons.notifications,
                              Colors.orange.shade600,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),

              // Módulos principales
              const Text(
                'Módulos',
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),

              SizedBox(
                height: 200,
                child: GridView.count(
                  crossAxisCount: 2,
                  crossAxisSpacing: 16,
                  mainAxisSpacing: 16,
                  children: [
                    _buildModuleCard(
                      'Tarjetas',
                      Icons.credit_card,
                      Colors.blue,
                      () => _navigateToModule('tarjetas'),
                    ),
                    _buildModuleCard(
                      'Gastos',
                      Icons.receipt_long,
                      Colors.orange,
                      () => _navigateToModule('gastos'),
                    ),
                    _buildModuleCard(
                      'Pagos',
                      Icons.payment,
                      Colors.green,
                      () => _navigateToModule('pagos'),
                    ),
                    _buildModuleCard(
                      'Recordatorios',
                      Icons.notifications,
                      Colors.purple,
                      () => _navigateToModule('recordatorios'),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 80), // Space for bottom navigation
            ],
          ),
        ),
      ),
      bottomNavigationBar: BottomNavigationBar(
        type: BottomNavigationBarType.fixed,
        currentIndex: 0,
        selectedItemColor: Colors.green,
        unselectedItemColor: Colors.grey,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.dashboard),
            label: 'Dashboard',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.credit_card),
            label: 'Tarjetas',
          ),
          BottomNavigationBarItem(icon: Icon(Icons.receipt), label: 'Gastos'),
          BottomNavigationBarItem(icon: Icon(Icons.payment), label: 'Pagos'),
          BottomNavigationBarItem(
            icon: Icon(Icons.notifications),
            label: 'Recordatorios',
          ),
        ],
        onTap: (index) {
          // Navegación entre tabs
          switch (index) {
            case 1:
              _navigateToModule('tarjetas');
              break;
            case 2:
              _navigateToModule('gastos');
              break;
            case 3:
              _navigateToModule('pagos');
              break;
            case 4:
              _navigateToModule('recordatorios');
              break;
          }
        },
      ),
    );
  }

  Widget _buildSummaryItem(String label, String value, Color color) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(color: color.withOpacity(0.8), fontSize: 12),
        ),
        Text(
          value,
          style: TextStyle(
            color: color,
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }

  Widget _buildModuleCard(
    String title,
    IconData icon,
    Color color,
    VoidCallback onTap,
  ) {
    return Card(
      elevation: 4,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(borderRadius: BorderRadius.circular(10)),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 48, color: color),
              const SizedBox(height: 10),
              Text(
                title,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatItem(
    String label,
    String value,
    IconData icon,
    Color color,
  ) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Column(
        children: [
          Icon(icon, color: color, size: 24),
          const SizedBox(height: 4),
          Text(
            value,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          Text(
            label,
            style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
          ),
        ],
      ),
    );
  }

  bool _tieneAlertas() {
    return _finanzasService.tarjetas.any((t) => t.cercaDelLimite) ||
        _finanzasService.obtenerRecordatoriosPendientes().isNotEmpty;
  }

  List<Widget> _construirAlertas() {
    List<Widget> alertas = [];

    // Tarjetas cerca del límite
    final tarjetasCercaLimite = _finanzasService.tarjetas
        .where((t) => t.cercaDelLimite)
        .toList();
    for (final tarjeta in tarjetasCercaLimite) {
      alertas.add(
        Padding(
          padding: const EdgeInsets.only(bottom: 4),
          child: Text(
            '⚠️ ${tarjeta.nombre}: ${tarjeta.porcentajeUso.toStringAsFixed(0)}% del límite usado',
            style: TextStyle(fontSize: 12, color: Colors.orange.shade700),
          ),
        ),
      );
    }

    // Recordatorios pendientes urgentes
    final recordatoriosUrgentes = _finanzasService
        .obtenerRecordatoriosPendientes()
        .where((r) => r.esUrgente)
        .toList();
    for (final recordatorio in recordatoriosUrgentes) {
      alertas.add(
        Padding(
          padding: const EdgeInsets.only(bottom: 4),
          child: Text(
            '🔔 ${recordatorio.titulo}: ${recordatorio.estaVencido ? 'Vencido' : 'Vence hoy'}',
            style: TextStyle(fontSize: 12, color: Colors.orange.shade700),
          ),
        ),
      );
    }

    return alertas;
  }

  void _navigateToModule(String module) {
    switch (module) {
      case 'tarjetas':
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => const TarjetasScreen()),
        ).then((value) => setState(() {})); // Actualizar dashboard al regresar
        break;
      case 'gastos':
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => const GastosScreen()),
        ).then((value) => setState(() {})); // Actualizar dashboard al regresar
        break;
      case 'recordatorios':
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => const RecordatoriosScreen()),
        ).then((value) => setState(() {})); // Actualizar dashboard al regresar
        break;
      case 'pagos':
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => const PagosScreen()),
        ).then((value) => setState(() {})); // Actualizar dashboard al regresar
        break;
      case 'reportes':
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Módulo de reportes próximamente'),
            backgroundColor: Colors.green,
          ),
        );
        break;
      default:
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Navegando a $module'),
            backgroundColor: Colors.green,
          ),
        );
    }
  }
}
