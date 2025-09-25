enum CategoriaGasto {
  alimentacion,
  transporte,
  entretenimiento,
  salud,
  compras,
  servicios,
  educacion,
  hogar,
  viajes,
  otros,
}

extension CategoriaGastoExtension on CategoriaGasto {
  String get nombre {
    switch (this) {
      case CategoriaGasto.alimentacion:
        return 'Alimentación';
      case CategoriaGasto.transporte:
        return 'Transporte';
      case CategoriaGasto.entretenimiento:
        return 'Entretenimiento';
      case CategoriaGasto.salud:
        return 'Salud';
      case CategoriaGasto.compras:
        return 'Compras';
      case CategoriaGasto.servicios:
        return 'Servicios';
      case CategoriaGasto.educacion:
        return 'Educación';
      case CategoriaGasto.hogar:
        return 'Hogar';
      case CategoriaGasto.viajes:
        return 'Viajes';
      case CategoriaGasto.otros:
        return 'Otros';
    }
  }

  String get icono {
    switch (this) {
      case CategoriaGasto.alimentacion:
        return '🍽️';
      case CategoriaGasto.transporte:
        return '🚗';
      case CategoriaGasto.entretenimiento:
        return '🎬';
      case CategoriaGasto.salud:
        return '🏥';
      case CategoriaGasto.compras:
        return '🛒';
      case CategoriaGasto.servicios:
        return '⚡';
      case CategoriaGasto.educacion:
        return '📚';
      case CategoriaGasto.hogar:
        return '🏠';
      case CategoriaGasto.viajes:
        return '✈️';
      case CategoriaGasto.otros:
        return '📦';
    }
  }
}

class Gasto {
  final String id;
  final String descripcion;
  final double monto;
  final CategoriaGasto categoria;
  final String tarjetaId;
  final DateTime fecha;
  final String? notas;
  final bool esPagoEnCuotas;
  final int? numeroCuotas;
  final int? cuotaActual;

  Gasto({
    required this.id,
    required this.descripcion,
    required this.monto,
    required this.categoria,
    required this.tarjetaId,
    required this.fecha,
    this.notas,
    this.esPagoEnCuotas = false,
    this.numeroCuotas,
    this.cuotaActual,
  });

  // Verificar si es un gasto reciente (últimos 7 días)
  bool get esReciente {
    final now = DateTime.now();
    final diferencia = now.difference(fecha).inDays;
    return diferencia <= 7;
  }

  // Verificar si es un gasto de este mes
  bool get esDeEsteMes {
    final now = DateTime.now();
    return fecha.year == now.year && fecha.month == now.month;
  }

  // Obtener el monto de la cuota actual (si es pago en cuotas)
  double get montoCuotaActual {
    if (!esPagoEnCuotas || numeroCuotas == null) return monto;
    return monto / numeroCuotas!;
  }

  // Convertir a Map para almacenamiento
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'descripcion': descripcion,
      'monto': monto,
      'categoria': categoria.name, // Usar string del enum
      'tarjetaId': tarjetaId,
      'fecha': fecha.toIso8601String(), // Usar ISO string
      'esPagoEnCuotas': esPagoEnCuotas ? 1 : 0, // SQLite usa 1/0 para booleanos
      'numeroCuotas': numeroCuotas,
      'cuotaActual': cuotaActual,
    };
  }

  // Crear desde Map
  factory Gasto.fromMap(Map<String, dynamic> map) {
    return Gasto(
      id: map['id'] ?? '',
      descripcion: map['descripcion'] ?? '',
      monto: map['monto']?.toDouble() ?? 0.0,
      categoria: CategoriaGasto.values.firstWhere(
        (e) => e.name == (map['categoria'] ?? 'otros'),
        orElse: () => CategoriaGasto.otros,
      ),
      tarjetaId: map['tarjetaId'] ?? '',
      fecha: DateTime.parse(map['fecha'] ?? DateTime.now().toIso8601String()),
      esPagoEnCuotas: (map['esPagoEnCuotas'] ?? 0) == 1,
      numeroCuotas: map['numeroCuotas'],
      cuotaActual: map['cuotaActual'],
    );
  }

  // Copiar con modificaciones
  Gasto copyWith({
    String? id,
    String? descripcion,
    double? monto,
    CategoriaGasto? categoria,
    String? tarjetaId,
    DateTime? fecha,
    String? notas,
    bool? esPagoEnCuotas,
    int? numeroCuotas,
    int? cuotaActual,
  }) {
    return Gasto(
      id: id ?? this.id,
      descripcion: descripcion ?? this.descripcion,
      monto: monto ?? this.monto,
      categoria: categoria ?? this.categoria,
      tarjetaId: tarjetaId ?? this.tarjetaId,
      fecha: fecha ?? this.fecha,
      notas: notas ?? this.notas,
      esPagoEnCuotas: esPagoEnCuotas ?? this.esPagoEnCuotas,
      numeroCuotas: numeroCuotas ?? this.numeroCuotas,
      cuotaActual: cuotaActual ?? this.cuotaActual,
    );
  }

  @override
  String toString() {
    return 'Gasto{id: $id, descripcion: $descripcion, monto: $monto, categoria: ${categoria.nombre}, fecha: ${fecha.day}/${fecha.month}/${fecha.year}}';
  }
}
