import 'package:flutter/material.dart';
import '../services/configuracion_service.dart';

class ConfiguracionesScreen extends StatefulWidget {
  const ConfiguracionesScreen({Key? key}) : super(key: key);

  @override
  ConfiguracionesScreenState createState() => ConfiguracionesScreenState();
}

class ConfiguracionesScreenState extends State<ConfiguracionesScreen> {
  final ConfiguracionService _configService = ConfiguracionService();

  bool _temaOscuro = false;
  String _monedaSeleccionada = 'USD';
  bool _notificacionesHabilitadas = true;
  int _horaRecordatorios = 9;
  int _diasAntesVencimiento = 3;
  int _porcentajeLimiteCredito = 80;

  final List<String> _monedas = ['USD', 'EUR', 'MXN', 'COP'];
  final List<String> _nombreMonedas = [
    'Dólar Americano (USD)',
    'Euro (EUR)',
    'Peso Mexicano (MXN)',
    'Peso Colombiano (COP)',
  ];

  @override
  void initState() {
    super.initState();
    _cargarConfiguraciones();
  }

  void _cargarConfiguraciones() {
    setState(() {
      _temaOscuro = _configService.temaOscuro;
      _monedaSeleccionada = _configService.moneda;
      _notificacionesHabilitadas = _configService.notificacionesHabilitadas;
      _horaRecordatorios = _configService.horaRecordatorios;
      _diasAntesVencimiento = _configService.diasAntesVencimiento;
      _porcentajeLimiteCredito = _configService.porcentajeLimiteCredito;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Configuraciones'),
        backgroundColor: Colors.blue[600],
        foregroundColor: Colors.white,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _buildSeccionTema(),
          const SizedBox(height: 20),
          _buildSeccionMoneda(),
          const SizedBox(height: 20),
          _buildSeccionNotificaciones(),
          const SizedBox(height: 20),
          _buildSeccionOtros(),
        ],
      ),
    );
  }

  Widget _buildSeccionTema() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Apariencia',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            SwitchListTile(
              title: const Text('Tema Oscuro'),
              subtitle: const Text('Cambiar entre tema claro y oscuro'),
              value: _temaOscuro,
              onChanged: (value) async {
                setState(() {
                  _temaOscuro = value;
                });
                await _configService.setTemaOscuro(value);
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        'Tema ${value ? 'oscuro' : 'claro'} activado',
                      ),
                      duration: const Duration(seconds: 1),
                    ),
                  );
                }
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSeccionMoneda() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Moneda',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            ListTile(
              title: const Text('Moneda Principal'),
              subtitle: Text(
                'Actual: $_monedaSeleccionada (${_configService.simboloMoneda})',
              ),
              trailing: const Icon(Icons.arrow_forward_ios),
              onTap: () => _mostrarSelectorMoneda(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSeccionNotificaciones() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Notificaciones',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            SwitchListTile(
              title: const Text('Notificaciones'),
              subtitle: const Text('Recibir recordatorios y alertas'),
              value: _notificacionesHabilitadas,
              onChanged: (value) async {
                setState(() {
                  _notificacionesHabilitadas = value;
                });
                await _configService.setNotificacionesHabilitadas(value);
              },
            ),
            if (_notificacionesHabilitadas) ...[
              ListTile(
                title: const Text('Hora de Recordatorios'),
                subtitle: Text('$_horaRecordatorios:00'),
                trailing: const Icon(Icons.access_time),
                onTap: () => _seleccionarHora(),
              ),
              ListTile(
                title: const Text('Días Antes del Vencimiento'),
                subtitle: Text('$_diasAntesVencimiento días'),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.remove),
                      onPressed: _diasAntesVencimiento > 1
                          ? () => _cambiarDiasVencimiento(-1)
                          : null,
                    ),
                    IconButton(
                      icon: const Icon(Icons.add),
                      onPressed: _diasAntesVencimiento < 30
                          ? () => _cambiarDiasVencimiento(1)
                          : null,
                    ),
                  ],
                ),
              ),
              ListTile(
                title: const Text('Alerta de Límite de Crédito'),
                subtitle: Text('$_porcentajeLimiteCredito%'),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.remove),
                      onPressed: _porcentajeLimiteCredito > 50
                          ? () => _cambiarPorcentajeLimite(-5)
                          : null,
                    ),
                    IconButton(
                      icon: const Icon(Icons.add),
                      onPressed: _porcentajeLimiteCredito < 100
                          ? () => _cambiarPorcentajeLimite(5)
                          : null,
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

  Widget _buildSeccionOtros() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Otros',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            ListTile(
              title: const Text('Restablecer Configuraciones'),
              subtitle: const Text('Volver a la configuración por defecto'),
              leading: const Icon(Icons.restore, color: Colors.orange),
              onTap: () => _mostrarDialogoRestablecimiento(),
            ),
            ListTile(
              title: const Text('Información de la App'),
              subtitle: const Text('Versión 1.0.0'),
              leading: const Icon(Icons.info, color: Colors.blue),
              onTap: () => _mostrarInformacionApp(),
            ),
          ],
        ),
      ),
    );
  }

  void _mostrarSelectorMoneda() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Seleccionar Moneda'),
        content: SizedBox(
          width: double.minPositive,
          child: ListView.builder(
            shrinkWrap: true,
            itemCount: _monedas.length,
            itemBuilder: (context, index) {
              final moneda = _monedas[index];
              final nombre = _nombreMonedas[index];
              return RadioListTile<String>(
                title: Text(nombre),
                value: moneda,
                groupValue: _monedaSeleccionada,
                onChanged: (value) async {
                  if (value != null) {
                    setState(() {
                      _monedaSeleccionada = value;
                    });
                    await _configService.setMoneda(value);
                    if (context.mounted) {
                      Navigator.pop(context);
                    }
                  }
                },
              );
            },
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
        ],
      ),
    );
  }

  void _seleccionarHora() async {
    final TimeOfDay? hora = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: _horaRecordatorios, minute: 0),
      builder: (context, child) {
        return MediaQuery(
          data: MediaQuery.of(context).copyWith(alwaysUse24HourFormat: true),
          child: child!,
        );
      },
    );

    if (hora != null) {
      setState(() {
        _horaRecordatorios = hora.hour;
      });
      await _configService.setHoraRecordatorios(hora.hour);
    }
  }

  void _cambiarDiasVencimiento(int cambio) async {
    final nuevoValor = _diasAntesVencimiento + cambio;
    if (nuevoValor >= 1 && nuevoValor <= 30) {
      setState(() {
        _diasAntesVencimiento = nuevoValor;
      });
      await _configService.setDiasAntesVencimiento(nuevoValor);
    }
  }

  void _cambiarPorcentajeLimite(int cambio) async {
    final nuevoValor = _porcentajeLimiteCredito + cambio;
    if (nuevoValor >= 50 && nuevoValor <= 100) {
      setState(() {
        _porcentajeLimiteCredito = nuevoValor;
      });
      await _configService.setPorcentajeLimiteCredito(nuevoValor);
    }
  }

  void _mostrarDialogoRestablecimiento() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Restablecer Configuraciones'),
        content: const Text(
          '¿Estás seguro de que deseas restablecer todas las configuraciones a sus valores por defecto?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () async {
              await _configService.limpiarConfiguraciones();
              _cargarConfiguraciones();
              if (context.mounted) {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Configuraciones restablecidas'),
                    duration: Duration(seconds: 2),
                  ),
                );
              }
            },
            child: const Text('Restablecer'),
          ),
        ],
      ),
    );
  }

  void _mostrarInformacionApp() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Finanzas App'),
        content: const Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Versión: 1.0.0'),
            SizedBox(height: 8),
            Text('Desarrollado con Flutter'),
            SizedBox(height: 8),
            Text('Gestión de finanzas personales'),
            Text('• Tarjetas de crédito y débito'),
            Text('• Control de gastos'),
            Text('• Seguimiento de deudas'),
            Text('• Recordatorios de pagos'),
            Text('• Reportes básicos'),
          ],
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
}
