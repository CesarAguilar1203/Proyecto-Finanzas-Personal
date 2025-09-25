import 'dart:convert';

enum TipoDeuda {
  tarjetaCredito,
  prestamoBancario,
  prestamoPersonal,
  credito,
  hipoteca,
  otro,
}

extension TipoDeudaExtension on TipoDeuda {
  String get nombre {
    switch (this) {
      case TipoDeuda.tarjetaCredito:
        return 'Tarjeta de Crédito';
      case TipoDeuda.prestamoBancario:
        return 'Préstamo Bancario';
      case TipoDeuda.prestamoPersonal:
        return 'Préstamo Personal';
      case TipoDeuda.credito:
        return 'Crédito';
      case TipoDeuda.hipoteca:
        return 'Hipoteca';
      case TipoDeuda.otro:
        return 'Otro';
    }
  }

  String get icono {
    switch (this) {
      case TipoDeuda.tarjetaCredito:
        return '💳';
      case TipoDeuda.prestamoBancario:
        return '🏛️';
      case TipoDeuda.prestamoPersonal:
        return '🤝';
      case TipoDeuda.credito:
        return '💰';
      case TipoDeuda.hipoteca:
        return '🏠';
      case TipoDeuda.otro:
        return '📄';
    }
  }
}

class Deuda {
  final String id;
  final String nombre;
  final TipoDeuda tipo;
  final double montoOriginal;
  double montoActual;
  final double tasaInteresMensual; // Porcentaje mensual
  final double pagoMinimo;
  final DateTime fechaVencimiento;
  final String? entidad; // Banco o institución
  final String? notas;
  final List<PagoDeuda> historialPagos;

  Deuda({
    required this.id,
    required this.nombre,
    required this.tipo,
    required this.montoOriginal,
    required this.montoActual,
    required this.tasaInteresMensual,
    required this.pagoMinimo,
    required this.fechaVencimiento,
    this.entidad,
    this.notas,
    List<PagoDeuda>? historialPagos,
  }) : historialPagos = historialPagos ?? [];

  // Calcular interés mensual
  double get interesMensual => montoActual * (tasaInteresMensual / 100);

  // Porcentaje pagado del total
  double get porcentajePagado =>
      ((montoOriginal - montoActual) / montoOriginal) * 100;

  // Días hasta vencimiento
  int get diasHastaVencimiento =>
      fechaVencimiento.difference(DateTime.now()).inDays;

  // Verificar si está vencida
  bool get estaVencida => DateTime.now().isAfter(fechaVencimiento);

  // Verificar si está próxima a vencer (dentro de 7 días)
  bool get proximaAVencer =>
      diasHastaVencimiento <= 7 && diasHastaVencimiento > 0;

  // Calcular cuánto tiempo tomará pagar solo con pagos mínimos
  int mesesParaPagarConMinimo() {
    if (pagoMinimo <= interesMensual) return -1; // Nunca se pagará

    double saldo = montoActual;
    int meses = 0;

    while (saldo > 0 && meses < 600) {
      // Límite para evitar bucle infinito
      double interes = saldo * (tasaInteresMensual / 100);
      saldo = saldo + interes - pagoMinimo;
      meses++;
      if (saldo <= 0) break;
    }

    return meses == 600 ? -1 : meses;
  }

  // Convertir a mapa para almacenamiento
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'nombre': nombre,
      'tipo': tipo.index,
      'montoOriginal': montoOriginal,
      'montoActual': montoActual,
      'tasaInteresMensual': tasaInteresMensual,
      'pagoMinimo': pagoMinimo,
      'fechaVencimiento': fechaVencimiento.millisecondsSinceEpoch,
      'entidad': entidad,
      'notas': notas,
      'historialPagos': historialPagos.map((pago) => pago.toMap()).toList(),
    };
  }

  // Crear desde mapa
  factory Deuda.fromMap(Map<String, dynamic> map) {
    return Deuda(
      id: map['id'] ?? '',
      nombre: map['nombre'] ?? '',
      tipo: TipoDeuda.values[map['tipo'] ?? 0],
      montoOriginal: (map['montoOriginal'] ?? 0.0).toDouble(),
      montoActual: (map['montoActual'] ?? 0.0).toDouble(),
      tasaInteresMensual: (map['tasaInteresMensual'] ?? 0.0).toDouble(),
      pagoMinimo: (map['pagoMinimo'] ?? 0.0).toDouble(),
      fechaVencimiento: DateTime.fromMillisecondsSinceEpoch(
        map['fechaVencimiento'] ?? 0,
      ),
      entidad: map['entidad'],
      notas: map['notas'],
      historialPagos:
          (map['historialPagos'] as List<dynamic>?)
              ?.map((pago) => PagoDeuda.fromMap(pago))
              .toList() ??
          [],
    );
  }

  // Convertir a JSON
  String toJson() => json.encode(toMap());

  // Crear desde JSON
  factory Deuda.fromJson(String source) => Deuda.fromMap(json.decode(source));

  // Crear copia con cambios
  Deuda copyWith({
    String? id,
    String? nombre,
    TipoDeuda? tipo,
    double? montoOriginal,
    double? montoActual,
    double? tasaInteresMensual,
    double? pagoMinimo,
    DateTime? fechaVencimiento,
    String? entidad,
    String? notas,
    List<PagoDeuda>? historialPagos,
  }) {
    return Deuda(
      id: id ?? this.id,
      nombre: nombre ?? this.nombre,
      tipo: tipo ?? this.tipo,
      montoOriginal: montoOriginal ?? this.montoOriginal,
      montoActual: montoActual ?? this.montoActual,
      tasaInteresMensual: tasaInteresMensual ?? this.tasaInteresMensual,
      pagoMinimo: pagoMinimo ?? this.pagoMinimo,
      fechaVencimiento: fechaVencimiento ?? this.fechaVencimiento,
      entidad: entidad ?? this.entidad,
      notas: notas ?? this.notas,
      historialPagos: historialPagos ?? this.historialPagos,
    );
  }

  @override
  String toString() {
    return 'Deuda(id: $id, nombre: $nombre, tipo: $tipo, montoActual: $montoActual, fechaVencimiento: $fechaVencimiento)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Deuda && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;
}

// Clase para representar un pago de deuda
class PagoDeuda {
  final String id;
  final double monto;
  final DateTime fecha;
  final String? metodoPago;
  final String? notas;

  PagoDeuda({
    required this.id,
    required this.monto,
    required this.fecha,
    this.metodoPago,
    this.notas,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'monto': monto,
      'fecha': fecha.millisecondsSinceEpoch,
      'metodoPago': metodoPago,
      'notas': notas,
    };
  }

  factory PagoDeuda.fromMap(Map<String, dynamic> map) {
    return PagoDeuda(
      id: map['id'] ?? '',
      monto: (map['monto'] ?? 0.0).toDouble(),
      fecha: DateTime.fromMillisecondsSinceEpoch(map['fecha'] ?? 0),
      metodoPago: map['metodoPago'],
      notas: map['notas'],
    );
  }

  String toJson() => json.encode(toMap());

  factory PagoDeuda.fromJson(String source) =>
      PagoDeuda.fromMap(json.decode(source));

  @override
  String toString() {
    return 'PagoDeuda(id: $id, monto: $monto, fecha: $fecha, metodoPago: $metodoPago)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is PagoDeuda && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;
}
