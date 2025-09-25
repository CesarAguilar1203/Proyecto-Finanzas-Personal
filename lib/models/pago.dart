enum EstadoPago { pendiente, pagado, vencido }

class Pago {
  final String id;
  final String nombre;
  final String descripcion;
  final double monto;
  final DateTime fechaVencimiento;
  final DateTime fechaCorte;
  final String categoria;
  final EstadoPago estado;
  final String? tarjetaAsociadaId; // Si está asociado a una tarjeta de crédito
  final bool esRecurrente;
  final int? diaRecurrencia; // Día del mes para pagos recurrentes

  Pago({
    required this.id,
    required this.nombre,
    required this.descripcion,
    required this.monto,
    required this.fechaVencimiento,
    required this.fechaCorte,
    this.categoria = 'General',
    this.estado = EstadoPago.pendiente,
    this.tarjetaAsociadaId,
    this.esRecurrente = true,
    this.diaRecurrencia,
  });

  // Calcular días hasta el vencimiento
  int get diasHastaVencimiento {
    final hoy = DateTime.now();
    final diferencia = fechaVencimiento.difference(hoy).inDays;
    return diferencia;
  }

  // Verificar si el pago está vencido
  bool get estaVencido {
    return DateTime.now().isAfter(fechaVencimiento) &&
        estado == EstadoPago.pendiente;
  }

  // Verificar si es tiempo de hacer el corte
  bool get esHoraDeCorte {
    final hoy = DateTime.now();
    return hoy.isAfter(fechaCorte);
  }

  // Color según el estado
  String get colorEstado {
    switch (estado) {
      case EstadoPago.pagado:
        return 'green';
      case EstadoPago.vencido:
        return 'red';
      case EstadoPago.pendiente:
        if (diasHastaVencimiento <= 3) return 'orange';
        return 'blue';
    }
  }

  // Icono según la categoría
  String get iconoCategoria {
    switch (categoria.toLowerCase()) {
      case 'tarjeta':
        return '💳';
      case 'servicios':
        return '🏠';
      case 'suscripcion':
        return '📱';
      case 'prestamo':
        return '💰';
      default:
        return '📄';
    }
  }

  // Generar el siguiente pago (para recurrentes)
  Pago generarSiguientePago() {
    if (!esRecurrente) return this;

    final proximoMes = DateTime(
      fechaVencimiento.year,
      fechaVencimiento.month + 1,
      diaRecurrencia ?? fechaVencimiento.day,
    );

    final proximoCorte = DateTime(
      fechaCorte.year,
      fechaCorte.month + 1,
      fechaCorte.day,
    );

    return Pago(
      id: '${id}_${proximoMes.month}_${proximoMes.year}',
      nombre: nombre,
      descripcion: descripcion,
      monto: monto,
      fechaVencimiento: proximoMes,
      fechaCorte: proximoCorte,
      categoria: categoria,
      estado: EstadoPago.pendiente,
      tarjetaAsociadaId: tarjetaAsociadaId,
      esRecurrente: true,
      diaRecurrencia: diaRecurrencia,
    );
  }

  // Convertir a Map para almacenamiento
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'nombre': nombre,
      'descripcion': descripcion,
      'monto': monto,
      'fechaVencimiento': fechaVencimiento.toIso8601String(),
      'fechaCorte': fechaCorte.toIso8601String(),
      'categoria': categoria,
      'estado': estado.index,
      'tarjetaAsociadaId': tarjetaAsociadaId,
      'esRecurrente': esRecurrente ? 1 : 0,
      'diaRecurrencia': diaRecurrencia,
    };
  }

  // Crear desde Map
  static Pago fromMap(Map<String, dynamic> map) {
    return Pago(
      id: map['id'],
      nombre: map['nombre'],
      descripcion: map['descripcion'],
      monto: map['monto']?.toDouble() ?? 0.0,
      fechaVencimiento: DateTime.parse(map['fechaVencimiento']),
      fechaCorte: DateTime.parse(map['fechaCorte']),
      categoria: map['categoria'] ?? 'General',
      estado: EstadoPago.values[map['estado'] ?? 0],
      tarjetaAsociadaId: map['tarjetaAsociadaId'],
      esRecurrente: map['esRecurrente'] == 1,
      diaRecurrencia: map['diaRecurrencia'],
    );
  }

  // Crear copia con cambios
  Pago copyWith({
    String? id,
    String? nombre,
    String? descripcion,
    double? monto,
    DateTime? fechaVencimiento,
    DateTime? fechaCorte,
    String? categoria,
    EstadoPago? estado,
    String? tarjetaAsociadaId,
    bool? esRecurrente,
    int? diaRecurrencia,
  }) {
    return Pago(
      id: id ?? this.id,
      nombre: nombre ?? this.nombre,
      descripcion: descripcion ?? this.descripcion,
      monto: monto ?? this.monto,
      fechaVencimiento: fechaVencimiento ?? this.fechaVencimiento,
      fechaCorte: fechaCorte ?? this.fechaCorte,
      categoria: categoria ?? this.categoria,
      estado: estado ?? this.estado,
      tarjetaAsociadaId: tarjetaAsociadaId ?? this.tarjetaAsociadaId,
      esRecurrente: esRecurrente ?? this.esRecurrente,
      diaRecurrencia: diaRecurrencia ?? this.diaRecurrencia,
    );
  }
}
