import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ConfiguracionService {
  static final ConfiguracionService _instance =
      ConfiguracionService._internal();
  factory ConfiguracionService() => _instance;
  ConfiguracionService._internal();

  SharedPreferences? _prefs;

  // Notificadores para cambios en tiempo real
  final ValueNotifier<bool> _temaOscuroNotifier = ValueNotifier<bool>(false);
  ValueNotifier<bool> get temaOscuroNotifier => _temaOscuroNotifier;

  Future<void> init() async {
    _prefs ??= await SharedPreferences.getInstance();
    // Inicializar el notificador con el valor actual
    _temaOscuroNotifier.value = temaOscuro;
  }

  // ===== CONFIGURACIONES GENERALES =====

  // Tema oscuro/claro
  bool get temaOscuro => _prefs?.getBool('tema_oscuro') ?? false;
  Future<void> setTemaOscuro(bool valor) async {
    await _prefs?.setBool('tema_oscuro', valor);
    _temaOscuroNotifier.value = valor; // Notificar el cambio
  }

  // Moneda
  String get moneda => _prefs?.getString('moneda') ?? 'USD';
  Future<void> setMoneda(String moneda) async {
    await _prefs?.setString('moneda', moneda);
  }

  // Símbolo de moneda
  String get simboloMoneda {
    switch (moneda) {
      case 'USD':
        return '\$';
      case 'EUR':
        return '€';
      case 'MXN':
        return '\$';
      case 'COP':
        return '\$';
      default:
        return '\$';
    }
  }

  // Notificaciones habilitadas
  bool get notificacionesHabilitadas =>
      _prefs?.getBool('notificaciones') ?? true;
  Future<void> setNotificacionesHabilitadas(bool valor) async {
    await _prefs?.setBool('notificaciones', valor);
  }

  // Primera vez usando la app
  bool get esPrimeraVez => _prefs?.getBool('primera_vez') ?? true;
  Future<void> setPrimeraVez(bool valor) async {
    await _prefs?.setBool('primera_vez', valor);
  }

  // ===== CONFIGURACIONES DE NOTIFICACIONES =====

  // Hora de recordatorios diarios
  int get horaRecordatorios => _prefs?.getInt('hora_recordatorios') ?? 9;
  Future<void> setHoraRecordatorios(int hora) async {
    await _prefs?.setInt('hora_recordatorios', hora);
  }

  // Días antes del vencimiento para notificar
  int get diasAntesVencimiento => _prefs?.getInt('dias_antes_vencimiento') ?? 3;
  Future<void> setDiasAntesVencimiento(int dias) async {
    await _prefs?.setInt('dias_antes_vencimiento', dias);
  }

  // Notificar cuando se acerque al límite de crédito (porcentaje)
  int get porcentajeLimiteCredito => _prefs?.getInt('porcentaje_limite') ?? 80;
  Future<void> setPorcentajeLimiteCredito(int porcentaje) async {
    await _prefs?.setInt('porcentaje_limite', porcentaje);
  }

  // ===== UTILIDADES =====

  // Limpiar todas las configuraciones
  Future<void> limpiarConfiguraciones() async {
    await _prefs?.clear();
  }

  // Obtener todas las configuraciones como Map
  Map<String, dynamic> obtenerTodasLasConfiguraciones() {
    return {
      'tema_oscuro': temaOscuro,
      'moneda': moneda,
      'notificaciones': notificacionesHabilitadas,
      'hora_recordatorios': horaRecordatorios,
      'dias_antes_vencimiento': diasAntesVencimiento,
      'porcentaje_limite': porcentajeLimiteCredito,
      'primera_vez': esPrimeraVez,
    };
  }
}
