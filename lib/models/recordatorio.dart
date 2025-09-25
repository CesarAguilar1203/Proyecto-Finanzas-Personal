enum TipoRecordatorio {
  pagoTarjeta,
  corTarjeta,
  pagoDeuda,
  limiteCredito,
  personalizado,
}

extension TipoRecordatorioExtension on TipoRecordatorio {
  String get nombre {
    switch (this) {
      case TipoRecordatorio.pagoTarjeta:
        return 'Pago de Tarjeta';
      case TipoRecordatorio.corTarjeta:
        return 'Corte de Tarjeta';
      case TipoRecordatorio.pagoDeuda:
        return 'Pago de Deuda';
      case TipoRecordatorio.limiteCredito:
        return 'Límite de Crédito';
      case TipoRecordatorio.personalizado:
        return 'Recordatorio Personal';
    }
  }

  String get icono {
    switch (this) {
      case TipoRecordatorio.pagoTarjeta:
        return '💳';
      case TipoRecordatorio.corTarjeta:
        return '✂️';
      case TipoRecordatorio.pagoDeuda:
        return '💰';
      case TipoRecordatorio.limiteCredito:
        return '⚠️';
      case TipoRecordatorio.personalizado:
        return '📝';
    }
  }
}

enum PrioridadRecordatorio { baja, media, alta, urgente }

extension PrioridadRecordatorioExtension on PrioridadRecordatorio {
  String get nombre {
    switch (this) {
      case PrioridadRecordatorio.baja:
        return 'Baja';
      case PrioridadRecordatorio.media:
        return 'Media';
      case PrioridadRecordatorio.alta:
        return 'Alta';
      case PrioridadRecordatorio.urgente:
        return 'Urgente';
    }
  }
}

class Recordatorio {
  final String id;
  final String titulo;
  final String descripcion;
  final TipoRecordatorio tipo;
  final DateTime fechaVencimiento;
  final PrioridadRecordatorio prioridad;
  final bool esRecurrente;
  final int? diasAnticipacion; // Días antes para notificar
  final String? tarjetaId; // Si está relacionado con una tarjeta
  final String? deudaId; // Si está relacionado con una deuda
  bool completado;
  final DateTime fechaCreacion;

  Recordatorio({
    required this.id,
    required this.titulo,
    required this.descripcion,
    required this.tipo,
    required this.fechaVencimiento,
    this.prioridad = PrioridadRecordatorio.media,
    this.esRecurrente = false,
    this.diasAnticipacion = 1,
    this.tarjetaId,
    this.deudaId,
    this.completado = false,
    DateTime? fechaCreacion,
  }) : fechaCreacion = fechaCreacion ?? DateTime.now();

  // Días hasta vencimiento
  int get diasHastaVencimiento =>
      fechaVencimiento.difference(DateTime.now()).inDays;

  // Verificar si está vencido
  bool get estaVencido => DateTime.now().isAfter(fechaVencimiento);

  // Verificar si debe notificar
  bool get debeNotificar {
    if (completado) return false;
    if (estaVencido) return true;

    final diasAntes = diasAnticipacion ?? 1;
    return diasHastaVencimiento <= diasAntes;
  }

  // Verificar si es urgente (vence hoy o ya venció)
  bool get esUrgente => diasHastaVencimiento <= 0;

  // Obtener próxima fecha de vencimiento para recordatorios recurrentes
  DateTime get proximoVencimiento {
    if (!esRecurrente) return fechaVencimiento;

    DateTime proxima = fechaVencimiento;
    final ahora = DateTime.now();

    // Para recordatorios de tarjetas, se repite mensualmente
    if (tipo == TipoRecordatorio.pagoTarjeta ||
        tipo == TipoRecordatorio.corTarjeta) {
      while (proxima.isBefore(ahora)) {
        proxima = DateTime(proxima.year, proxima.month + 1, proxima.day);
      }
    }

    return proxima;
  }

  // Marcar como completado
  void marcarCompletado() {
    completado = true;
  }

  // Reiniciar para el próximo período (recordatorios recurrentes)
  void reiniciarParaProximoPeriodo() {
    if (esRecurrente) {
      completado = false;
    }
  }

  // Convertir a Map para almacenamiento
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'titulo': titulo,
      'descripcion': descripcion,
      'tipo': tipo.index,
      'fechaVencimiento': fechaVencimiento.millisecondsSinceEpoch,
      'prioridad': prioridad.index,
      'esRecurrente': esRecurrente,
      'diasAnticipacion': diasAnticipacion,
      'tarjetaId': tarjetaId,
      'deudaId': deudaId,
      'completado': completado,
      'fechaCreacion': fechaCreacion.millisecondsSinceEpoch,
    };
  }

  // Crear desde Map
  factory Recordatorio.fromMap(Map<String, dynamic> map) {
    return Recordatorio(
      id: map['id'] ?? '',
      titulo: map['titulo'] ?? '',
      descripcion: map['descripcion'] ?? '',
      tipo: TipoRecordatorio.values[map['tipo'] ?? 0],
      fechaVencimiento: DateTime.fromMillisecondsSinceEpoch(
        map['fechaVencimiento'] ?? 0,
      ),
      prioridad: PrioridadRecordatorio.values[map['prioridad'] ?? 1],
      esRecurrente: map['esRecurrente'] ?? false,
      diasAnticipacion: map['diasAnticipacion'],
      tarjetaId: map['tarjetaId'],
      deudaId: map['deudaId'],
      completado: map['completado'] ?? false,
      fechaCreacion: DateTime.fromMillisecondsSinceEpoch(
        map['fechaCreacion'] ?? DateTime.now().millisecondsSinceEpoch,
      ),
    );
  }

  // Copiar con modificaciones
  Recordatorio copyWith({
    String? id,
    String? titulo,
    String? descripcion,
    TipoRecordatorio? tipo,
    DateTime? fechaVencimiento,
    PrioridadRecordatorio? prioridad,
    bool? esRecurrente,
    int? diasAnticipacion,
    String? tarjetaId,
    String? deudaId,
    bool? completado,
    DateTime? fechaCreacion,
  }) {
    return Recordatorio(
      id: id ?? this.id,
      titulo: titulo ?? this.titulo,
      descripcion: descripcion ?? this.descripcion,
      tipo: tipo ?? this.tipo,
      fechaVencimiento: fechaVencimiento ?? this.fechaVencimiento,
      prioridad: prioridad ?? this.prioridad,
      esRecurrente: esRecurrente ?? this.esRecurrente,
      diasAnticipacion: diasAnticipacion ?? this.diasAnticipacion,
      tarjetaId: tarjetaId ?? this.tarjetaId,
      deudaId: deudaId ?? this.deudaId,
      completado: completado ?? this.completado,
      fechaCreacion: fechaCreacion ?? this.fechaCreacion,
    );
  }

  @override
  String toString() {
    return 'Recordatorio{id: $id, titulo: $titulo, tipo: ${tipo.nombre}, vencimiento: ${fechaVencimiento.day}/${fechaVencimiento.month}/${fechaVencimiento.year}, completado: $completado}';
  }
}
