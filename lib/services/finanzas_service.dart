import '../models/tarjeta.dart';
import '../models/gasto.dart';
import '../models/deuda.dart';
import '../models/pago.dart';
import '../models/recordatorio.dart';
import 'database_helper.dart';

class FinanzasService {
  // Database helper
  final DatabaseHelper _dbHelper = DatabaseHelper();

  // Listas en memoria (cache)
  List<Tarjeta> _tarjetas = [];
  List<Gasto> _gastos = [];
  List<Deuda> _deudas = [];
  List<Pago> _pagos = [];
  List<Recordatorio> _recordatorios = [];

  // Singleton para acceso global
  static final FinanzasService _instance = FinanzasService._internal();
  factory FinanzasService() => _instance;
  FinanzasService._internal() {
    _initializeDatabase();
  }

  // Future para saber cuándo está listo el servicio
  Future<void>? _initializationFuture;

  // Inicializar datos desde SQLite
  Future<void> _initializeDatabase() async {
    _initializationFuture ??= _cargarDatosDesdeDB();
    await _initializationFuture;
  }

  // Método público para esperar la inicialización
  Future<void> ensureInitialized() async {
    await _initializationFuture;
  }

  Future<void> _cargarDatosDesdeDB() async {
    try {
      _tarjetas = await _dbHelper.obtenerTarjetas();
      _gastos = await _dbHelper.obtenerGastos();
      _deudas = await _dbHelper.obtenerDeudas();
      _pagos = []; // Inicializar vacío hasta implementar en DB
      _recordatorios = await _dbHelper.obtenerRecordatorios();

      // Inicializar con listas vacías - sin datos de ejemplo
      // Procesar cortes automáticos al cargar
      await _procesarCortesAutomaticos();
    } catch (e) {
      print('Error cargando datos: $e');
      // Inicializar con listas vacías en caso de error
      _tarjetas = [];
      _gastos = [];
      _deudas = [];
      _pagos = [];
      _recordatorios = [];
    }
  }

  // Getters para listas
  List<Tarjeta> get tarjetas => List.unmodifiable(_tarjetas);
  List<Gasto> get gastos => List.unmodifiable(_gastos);
  List<Deuda> get deudas => List.unmodifiable(_deudas);
  List<Pago> get pagos => List.unmodifiable(_pagos);
  List<Recordatorio> get recordatorios => List.unmodifiable(_recordatorios);

  // ===== TARJETAS =====
  Future<void> agregarTarjeta(Tarjeta tarjeta) async {
    await _dbHelper.insertarTarjeta(tarjeta);
    _tarjetas.add(tarjeta);
  }

  Future<void> actualizarTarjeta(Tarjeta tarjeta) async {
    await _dbHelper.actualizarTarjeta(tarjeta);
    final index = _tarjetas.indexWhere((t) => t.id == tarjeta.id);
    if (index != -1) {
      _tarjetas[index] = tarjeta;
    }
  }

  Future<void> eliminarTarjeta(String id) async {
    await _dbHelper.eliminarTarjeta(id);
    _tarjetas.removeWhere((t) => t.id == id);
    // También eliminar gastos relacionados
    _gastos.removeWhere((g) => g.tarjetaId == id);
  }

  Tarjeta? obtenerTarjeta(String id) {
    try {
      return _tarjetas.firstWhere((t) => t.id == id);
    } catch (e) {
      return null;
    }
  }

  // ===== GASTOS =====
  Future<void> agregarGasto(Gasto gasto) async {
    await _dbHelper.insertarGasto(gasto);
    _gastos.add(gasto);
    // Actualizar saldo de la tarjeta según su tipo
    final tarjeta = obtenerTarjeta(gasto.tarjetaId);
    if (tarjeta != null) {
      double nuevoSaldo;
      if (tarjeta.tipo == TipoTarjeta.debito) {
        // Para débito: restar el gasto (porque gastamos dinero)
        nuevoSaldo = tarjeta.saldoActual - gasto.monto;
      } else {
        // Para crédito: sumar el gasto (porque aumenta la deuda)
        nuevoSaldo = tarjeta.saldoActual + gasto.monto;
      }

      final tarjetaActualizada = tarjeta.copyWith(saldoActual: nuevoSaldo);
      await actualizarTarjeta(tarjetaActualizada);
    }
  }

  Future<void> eliminarGasto(String id) async {
    final gasto = _gastos.firstWhere((g) => g.id == id);
    // Restar del saldo de la tarjeta
    final tarjeta = obtenerTarjeta(gasto.tarjetaId);
    if (tarjeta != null) {
      final tarjetaActualizada = tarjeta.copyWith(
        saldoActual: tarjeta.saldoActual - gasto.monto,
      );
      await actualizarTarjeta(tarjetaActualizada);
    }
    await _dbHelper.eliminarGasto(id);
    _gastos.removeWhere((g) => g.id == id);
  }

  List<Gasto> obtenerGastosPorTarjeta(String tarjetaId) {
    return _gastos.where((g) => g.tarjetaId == tarjetaId).toList();
  }

  List<Gasto> obtenerGastosDelMes([DateTime? fecha]) {
    final fechaRef = fecha ?? DateTime.now();
    return _gastos
        .where(
          (g) =>
              g.fecha.year == fechaRef.year && g.fecha.month == fechaRef.month,
        )
        .toList();
  }

  // ===== DEUDAS =====
  // ===== DEUDAS =====
  Future<void> agregarDeuda(Deuda deuda) async {
    await _dbHelper.insertarDeuda(deuda);
    _deudas.add(deuda);
  }

  Future<void> actualizarDeuda(Deuda deuda) async {
    await _dbHelper.actualizarDeuda(deuda);
    final index = _deudas.indexWhere((d) => d.id == deuda.id);
    if (index != -1) {
      _deudas[index] = deuda;
    }
  }

  Future<void> eliminarDeuda(String id) async {
    await _dbHelper.eliminarDeuda(id);
    _deudas.removeWhere((d) => d.id == id);
  }

  // Método para obtener una tarjeta por ID (usado en las pantallas de deudas)
  Tarjeta? obtenerTarjetaPorId(String id) {
    try {
      return _tarjetas.firstWhere((t) => t.id == id);
    } catch (e) {
      return null;
    }
  }

  // Método para calcular el total de deudas
  double calcularTotalDeudas() {
    return _deudas.fold(0, (sum, deuda) => sum + deuda.montoActual);
  }

  // Método para registrar pago de deuda
  void registrarPagoDeuda(String deudaId, double montoPago) {
    final index = _deudas.indexWhere((d) => d.id == deudaId);
    if (index != -1) {
      final deuda = _deudas[index];
      final montoRestante = deuda.montoActual - montoPago;
      final deudaActualizada = deuda.copyWith(
        montoActual: montoRestante > 0 ? montoRestante : 0,
      );
      _deudas[index] = deudaActualizada;
    }
  }

  List<Deuda> obtenerDeudasVencidas() {
    return _deudas.where((d) => d.estaVencida).toList();
  }

  List<Deuda> obtenerDeudasProximasAVencer() {
    return _deudas.where((d) => d.proximaAVencer).toList();
  }

  // ===== RECORDATORIOS =====
  Future<void> agregarRecordatorio(Recordatorio recordatorio) async {
    await _dbHelper.insertarRecordatorio(recordatorio);
    _recordatorios.add(recordatorio);
  }

  Future<void> actualizarRecordatorio(Recordatorio recordatorio) async {
    await _dbHelper.actualizarRecordatorio(recordatorio);
    final index = _recordatorios.indexWhere((r) => r.id == recordatorio.id);
    if (index != -1) {
      _recordatorios[index] = recordatorio;
    }
  }

  Future<void> eliminarRecordatorio(String id) async {
    await _dbHelper.eliminarRecordatorio(id);
    _recordatorios.removeWhere((r) => r.id == id);
  }

  List<Recordatorio> obtenerRecordatoriosPendientes() {
    return _recordatorios
        .where((r) => !r.completado && r.debeNotificar)
        .toList();
  }

  // ===== CÁLCULOS GENERALES =====
  double get deudaTotal {
    return _deudas.fold(0, (sum, deuda) => sum + deuda.montoActual);
  }

  double get limiteDisponibleTotal {
    return _tarjetas.fold(0, (sum, tarjeta) => sum + tarjeta.saldoDisponible);
  }

  double get limiteTotalCredito {
    return _tarjetas.fold(0, (sum, tarjeta) => sum + tarjeta.limiteCredito);
  }

  double get gastosTotalMesActual {
    final gastosDelMes = obtenerGastosDelMes();
    return gastosDelMes.fold(0, (sum, gasto) => sum + gasto.monto);
  }

  Map<CategoriaGasto, double> get gastosPorCategoria {
    final gastosDelMes = obtenerGastosDelMes();
    final Map<CategoriaGasto, double> resultado = {};

    for (final categoria in CategoriaGasto.values) {
      resultado[categoria] = gastosDelMes
          .where((g) => g.categoria == categoria)
          .fold(0, (sum, gasto) => sum + gasto.monto);
    }

    return resultado;
  }

  // Tarjeta con mayor uso
  Tarjeta? get tarjetaConMayorUso {
    if (_tarjetas.isEmpty) return null;
    return _tarjetas.reduce(
      (a, b) => a.porcentajeUso > b.porcentajeUso ? a : b,
    );
  }

  // ===== DATOS DE EJEMPLO =====
  Future<void> cargarDatosDeEjemplo() async {
    try {
      // Agregar tarjetas de ejemplo
      await agregarTarjeta(
        Tarjeta(
          id: '1',
          nombre: 'Visa Clásica',
          banco: 'Banco Nacional',
          tipo: TipoTarjeta.credito,
          limiteCredito: 50000.0,
          diaCorte: 15,
          diaPago: 5,
          color: 'blue',
          saldoActual: 12000.0,
        ),
      );

      await agregarTarjeta(
        Tarjeta(
          id: '2',
          nombre: 'MasterCard Gold',
          banco: 'Banco Internacional',
          tipo: TipoTarjeta.credito,
          limiteCredito: 100000.0,
          diaCorte: 20,
          diaPago: 10,
          color: 'gold',
          saldoActual: 25000.0,
        ),
      );

      // Agregar tarjeta de débito
      await agregarTarjeta(
        Tarjeta(
          id: '3',
          nombre: 'Débito Plus',
          banco: 'Banco Nacional',
          tipo: TipoTarjeta.debito,
          limiteCredito: 0.0,
          diaCorte: 1,
          diaPago: 1,
          color: 'green',
          saldoActual: 15000.0,
        ),
      );

      // Agregar gastos de ejemplo
      await agregarGasto(
        Gasto(
          id: '1',
          descripcion: 'Supermercado',
          monto: 1500.0,
          categoria: CategoriaGasto.alimentacion,
          tarjetaId: '1',
          fecha: DateTime.now().subtract(const Duration(days: 2)),
        ),
      );

      await agregarGasto(
        Gasto(
          id: '2',
          descripcion: 'Gasolina',
          monto: 800.0,
          categoria: CategoriaGasto.transporte,
          tarjetaId: '2',
          fecha: DateTime.now().subtract(const Duration(days: 1)),
        ),
      );

      // Agregar deuda de ejemplo
      await agregarDeuda(
        Deuda(
          id: '1',
          nombre: 'Préstamo Personal',
          tipo: TipoDeuda.prestamoPersonal,
          montoOriginal: 50000.0,
          montoActual: 35000.0,
          tasaInteresMensual: 2.5,
          pagoMinimo: 2000.0,
          fechaVencimiento: DateTime.now().add(const Duration(days: 15)),
          entidad: 'Banco Nacional',
        ),
      );

      print('Datos de ejemplo cargados exitosamente');
    } catch (e) {
      print('Error cargando datos de ejemplo: $e');
      // Al menos asegurar que las listas estén inicializadas
      _tarjetas = _tarjetas.isNotEmpty ? _tarjetas : [];
      _gastos = _gastos.isNotEmpty ? _gastos : [];
      _deudas = _deudas.isNotEmpty ? _deudas : [];
      _recordatorios = _recordatorios.isNotEmpty ? _recordatorios : [];
    }
  }

  // =================== NUEVOS MÉTODOS PARA SISTEMA DE PAGOS ===================

  // Procesar cortes automáticos
  Future<void> _procesarCortesAutomaticos() async {
    final hoy = DateTime.now();

    // Generar pagos automáticamente desde tarjetas de crédito
    await _generarPagosDesdeTargetas();

    // Procesar cortes de tarjetas
    for (final tarjeta in _tarjetas.where(
      (t) => t.tipo == TipoTarjeta.credito,
    )) {
      final fechaCorte = DateTime(hoy.year, hoy.month, tarjeta.diaCorte);

      // Si pasó la fecha de corte, generar nuevo período
      if (hoy.isAfter(fechaCorte) && tarjeta.saldoActual > 0) {
        // Aquí se podría resetear o generar nuevo ciclo de pago
        // Por ahora mantenemos la deuda hasta que se pague manualmente
      }
    }
  }

  // Generar pagos automáticamente desde tarjetas de crédito
  Future<void> _generarPagosDesdeTargetas() async {
    final hoy = DateTime.now();

    for (final tarjeta in _tarjetas.where(
      (t) => t.tipo == TipoTarjeta.credito && t.saldoActual > 0,
    )) {
      final pagoExistente = _pagos.any(
        (p) =>
            p.tarjetaAsociadaId == tarjeta.id &&
            p.fechaVencimiento.month == hoy.month &&
            p.fechaVencimiento.year == hoy.year &&
            p.estado == EstadoPago.pendiente,
      );

      // Solo crear si no existe un pago pendiente para esta tarjeta este mes
      if (!pagoExistente) {
        final fechaVencimiento = DateTime(hoy.year, hoy.month, tarjeta.diaPago);

        // Si ya pasó la fecha, programar para el próximo mes
        final fechaFinal = fechaVencimiento.isBefore(hoy)
            ? DateTime(hoy.year, hoy.month + 1, tarjeta.diaPago)
            : fechaVencimiento;

        final nuevoPago = Pago(
          id: 'auto_${tarjeta.id}_${fechaFinal.month}_${fechaFinal.year}',
          nombre: 'Pago ${tarjeta.nombre}',
          descripcion: 'Pago automático de tarjeta ${tarjeta.banco}',
          monto: tarjeta.saldoActual, // El monto actual adeudado
          fechaVencimiento: fechaFinal,
          fechaCorte: DateTime(
            fechaFinal.year,
            fechaFinal.month,
            tarjeta.diaCorte,
          ),
          categoria: 'Tarjeta',
          estado: EstadoPago.pendiente,
          tarjetaAsociadaId: tarjeta.id,
          esRecurrente: true,
          diaRecurrencia: tarjeta.diaPago,
        );

        _pagos.add(nuevoPago);
      }
    }
  }

  // Métodos CRUD para pagos
  Future<void> agregarPago(Pago pago) async {
    _pagos.add(pago);
    // TODO: Guardar en base de datos cuando se implemente
  }

  Future<void> eliminarPago(String id) async {
    _pagos.removeWhere((pago) => pago.id == id);
    // TODO: Eliminar de base de datos
  }

  Future<void> actualizarEstadoPago(String id, EstadoPago nuevoEstado) async {
    final index = _pagos.indexWhere((pago) => pago.id == id);
    if (index != -1) {
      _pagos[index] = _pagos[index].copyWith(estado: nuevoEstado);
      // TODO: Actualizar en base de datos
    }
  }

  // Cálculos específicos para débito vs crédito
  double get dineroDisponibleDebito {
    return _tarjetas
        .where((tarjeta) => tarjeta.tipo == TipoTarjeta.debito)
        .fold(0.0, (sum, tarjeta) => sum + tarjeta.saldoActual);
  }

  double get deudaTotalCredito {
    return _tarjetas
        .where((tarjeta) => tarjeta.tipo == TipoTarjeta.credito)
        .fold(0.0, (sum, tarjeta) => sum + tarjeta.saldoActual);
  }

  double get limiteTotalTarjetasCredito {
    return _tarjetas
        .where((tarjeta) => tarjeta.tipo == TipoTarjeta.credito)
        .fold(0.0, (sum, tarjeta) => sum + tarjeta.limiteCredito);
  }

  double get disponibleTotalCredito {
    return limiteTotalTarjetasCredito - deudaTotalCredito;
  }

  // Obtener pagos por estado
  List<Pago> obtenerPagosPendientes() {
    return _pagos.where((pago) => pago.estado == EstadoPago.pendiente).toList();
  }

  List<Pago> obtenerPagosVencidos() {
    return _pagos.where((pago) => pago.estaVencido).toList();
  }

  List<Pago> obtenerPagosDelMes([DateTime? fecha]) {
    final fechaBusqueda = fecha ?? DateTime.now();
    return _pagos.where((pago) {
      return pago.fechaVencimiento.month == fechaBusqueda.month &&
          pago.fechaVencimiento.year == fechaBusqueda.year;
    }).toList();
  }

  // Obtener próximos pagos (siguientes 7 días)
  List<Pago> obtenerProximosPagos() {
    final hoy = DateTime.now();
    final proxima_semana = hoy.add(const Duration(days: 7));

    return _pagos.where((pago) {
      return pago.estado == EstadoPago.pendiente &&
          pago.fechaVencimiento.isAfter(hoy) &&
          pago.fechaVencimiento.isBefore(proxima_semana);
    }).toList();
  }

  // Monto total de pagos del mes
  double get montoTotalPagosDelMes {
    return obtenerPagosDelMes()
        .where((pago) => pago.estado == EstadoPago.pendiente)
        .fold(0.0, (sum, pago) => sum + pago.monto);
  }

  // MÉTODO PRINCIPAL: Pagar tarjeta automáticamente
  Future<bool> pagarTarjetaAutomatico(
    String tarjetaId, {
    double? montoPago,
  }) async {
    // Buscar la tarjeta
    final tarjetaIndex = _tarjetas.indexWhere((t) => t.id == tarjetaId);
    if (tarjetaIndex == -1) return false;

    final tarjeta = _tarjetas[tarjetaIndex];
    if (tarjeta.tipo != TipoTarjeta.credito) return false;

    // Calcular monto a pagar (completo o parcial)
    final montoAPagar = montoPago ?? tarjeta.saldoActual;
    final espagoCompleto =
        montoPago == null || montoPago >= tarjeta.saldoActual;

    // Verificar si hay suficiente efectivo disponible
    if (dineroDisponibleDebito < montoAPagar) return false;

    // 1. Reducir el saldo de la tarjeta de crédito
    _tarjetas[tarjetaIndex] = Tarjeta(
      id: tarjeta.id,
      nombre: tarjeta.nombre,
      banco: tarjeta.banco,
      tipo: tarjeta.tipo,
      limiteCredito: tarjeta.limiteCredito,
      diaCorte: tarjeta.diaCorte,
      diaPago: tarjeta.diaPago,
      color: tarjeta.color,
      saldoActual: tarjeta.saldoActual - montoAPagar,
    );

    // 2. Descontar del efectivo disponible (tarjetas débito)
    await _descontarDeEfectivo(montoAPagar);

    // 3. Si es pago completo, eliminar todos los gastos de esta tarjeta
    if (espagoCompleto) {
      await _eliminarGastosTarjeta(tarjetaId);
    }

    // 4. Marcar pago como completado si existe
    final pagoExistente = _pagos
        .where(
          (p) =>
              p.tarjetaAsociadaId == tarjetaId &&
              p.estado == EstadoPago.pendiente,
        )
        .firstOrNull;

    if (pagoExistente != null) {
      await actualizarEstadoPago(pagoExistente.id, EstadoPago.pagado);
    }

    // 5. Actualizar en base de datos
    await _dbHelper.actualizarTarjeta(_tarjetas[tarjetaIndex]);

    return true;
  }

  // Descontar dinero del efectivo disponible (tarjetas débito)
  Future<void> _descontarDeEfectivo(double monto) async {
    double montoRestante = monto;

    // Descontar proporcionalmente de las tarjetas de débito
    final tarjetasDebito = _tarjetas
        .where((t) => t.tipo == TipoTarjeta.debito && t.saldoActual > 0)
        .toList();

    for (int i = 0; i < tarjetasDebito.length && montoRestante > 0; i++) {
      final tarjeta = tarjetasDebito[i];
      final index = _tarjetas.indexWhere((t) => t.id == tarjeta.id);

      final descuento = montoRestante >= tarjeta.saldoActual
          ? tarjeta.saldoActual
          : montoRestante;

      _tarjetas[index] = Tarjeta(
        id: tarjeta.id,
        nombre: tarjeta.nombre,
        banco: tarjeta.banco,
        tipo: tarjeta.tipo,
        limiteCredito: tarjeta.limiteCredito,
        diaCorte: tarjeta.diaCorte,
        diaPago: tarjeta.diaPago,
        color: tarjeta.color,
        saldoActual: tarjeta.saldoActual - descuento,
      );

      montoRestante -= descuento;
      await _dbHelper.actualizarTarjeta(_tarjetas[index]);
    }
  }

  // Método para eliminar todos los gastos de una tarjeta específica
  Future<void> _eliminarGastosTarjeta(String tarjetaId) async {
    // Obtener todos los gastos de esta tarjeta
    final gastosAEliminar = _gastos
        .where((gasto) => gasto.tarjetaId == tarjetaId)
        .toList();

    // Eliminar cada gasto de la base de datos
    for (final gasto in gastosAEliminar) {
      await _dbHelper.eliminarGasto(gasto.id);
    }

    // Eliminar de la lista en memoria
    _gastos.removeWhere((gasto) => gasto.tarjetaId == tarjetaId);
  }
}
