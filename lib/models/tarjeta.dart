enum TipoTarjeta { credito, debito }

extension TipoTarjetaExtension on TipoTarjeta {
  String get nombre {
    switch (this) {
      case TipoTarjeta.credito:
        return 'Crédito';
      case TipoTarjeta.debito:
        return 'Débito';
    }
  }

  String get descripcion {
    switch (this) {
      case TipoTarjeta.credito:
        return 'Tarjeta de Crédito';
      case TipoTarjeta.debito:
        return 'Tarjeta de Débito';
    }
  }
}

class Tarjeta {
  final String id;
  final String nombre;
  final String banco;
  final TipoTarjeta tipo;
  final double
  limiteCredito; // Para crédito: límite real, Para débito: límite de gasto diario/mensual (opcional)
  final int diaCorte;
  final int diaPago;
  final String color; // Para identificar visualmente la tarjeta
  double
  saldoActual; // Para crédito: deuda actual, Para débito: saldo disponible

  Tarjeta({
    required this.id,
    required this.nombre,
    required this.banco,
    required this.tipo,
    required this.limiteCredito,
    required this.diaCorte,
    required this.diaPago,
    this.color = 'blue',
    this.saldoActual = 0.0,
  });

  // Calcular saldo disponible (diferente lógica para crédito vs débito)
  double get saldoDisponible {
    switch (tipo) {
      case TipoTarjeta.credito:
        return limiteCredito - saldoActual; // límite menos deuda
      case TipoTarjeta.debito:
        return saldoActual; // saldo actual en cuenta
    }
  }

  // Calcular porcentaje de uso (solo relevante para tarjetas de crédito)
  double get porcentajeUso {
    if (tipo == TipoTarjeta.debito) return 0.0;
    return limiteCredito > 0 ? (saldoActual / limiteCredito) * 100 : 0.0;
  }

  // Verificar si está cerca del límite (solo para crédito)
  bool get cercaDelLimite {
    if (tipo == TipoTarjeta.debito) return false;
    return porcentajeUso > 80;
  }

  // Días hasta el corte (solo relevante para crédito)
  int diasHastaCorte() {
    if (tipo == TipoTarjeta.debito) return 0;

    DateTime now = DateTime.now();
    DateTime fechaCorte = DateTime(now.year, now.month, diaCorte);

    if (fechaCorte.isBefore(now)) {
      fechaCorte = DateTime(now.year, now.month + 1, diaCorte);
    }

    return fechaCorte.difference(now).inDays;
  }

  // Días hasta el pago (solo relevante para crédito)
  int diasHastaPago() {
    if (tipo == TipoTarjeta.debito) return 0;

    DateTime now = DateTime.now();
    DateTime fechaPago = DateTime(now.year, now.month, diaPago);

    if (fechaPago.isBefore(now)) {
      fechaPago = DateTime(now.year, now.month + 1, diaPago);
    }

    return fechaPago.difference(now).inDays;
  }

  // Convertir a Map para almacenamiento
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'nombre': nombre,
      'banco': banco,
      'tipo': tipo.name, // Guardar como string
      'limiteCredito': limiteCredito,
      'diaCorte': diaCorte,
      'diaPago': diaPago,
      'color': color,
      'saldoActual': saldoActual,
    };
  }

  // Crear desde Map
  factory Tarjeta.fromMap(Map<String, dynamic> map) {
    return Tarjeta(
      id: map['id'] ?? '',
      nombre: map['nombre'] ?? '',
      banco: map['banco'] ?? '',
      tipo: TipoTarjeta.values.firstWhere(
        (e) => e.name == (map['tipo'] ?? 'credito'),
        orElse: () => TipoTarjeta.credito,
      ),
      limiteCredito: map['limiteCredito']?.toDouble() ?? 0.0,
      diaCorte: map['diaCorte']?.toInt() ?? 1,
      diaPago: map['diaPago']?.toInt() ?? 1,
      color: map['color'] ?? 'blue',
      saldoActual: map['saldoActual']?.toDouble() ?? 0.0,
    );
  }

  // Copiar con modificaciones
  Tarjeta copyWith({
    String? id,
    String? nombre,
    String? banco,
    TipoTarjeta? tipo,
    double? limiteCredito,
    int? diaCorte,
    int? diaPago,
    String? color,
    double? saldoActual,
  }) {
    return Tarjeta(
      id: id ?? this.id,
      nombre: nombre ?? this.nombre,
      banco: banco ?? this.banco,
      tipo: tipo ?? this.tipo,
      limiteCredito: limiteCredito ?? this.limiteCredito,
      diaCorte: diaCorte ?? this.diaCorte,
      diaPago: diaPago ?? this.diaPago,
      color: color ?? this.color,
      saldoActual: saldoActual ?? this.saldoActual,
    );
  }

  @override
  String toString() {
    return 'Tarjeta{id: $id, nombre: $nombre, banco: $banco, tipo: ${tipo.nombre}, saldo: $saldoActual, limite: $limiteCredito}';
  }
}
