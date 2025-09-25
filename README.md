# Finanzas App - Mi App de Finanzas Personal

Una aplicación completa de gestión financiera desarrollada en Flutter, optimizada para dispositivos Huawei y compatible con Android.

## Características Principales

### 💳 Gestión de Tarjetas

- **Tarjetas de Débito**: Manejo como dinero disponible para pagos y compras
- **Tarjetas de Crédito**: Control de deudas y límites de crédito
- **Funciones**: Agregar, editar, eliminar y recargar tarjetas

### 💰 Control de Gastos

- Registro detallado de gastos con categorías
- Vinculación automática con tarjetas
- Eliminación automática de gastos al pagar tarjetas de crédito

### 📊 Dashboard Inteligente

- Vista general de finanzas personales
- Separación clara entre dinero disponible (débito) y deudas (crédito)
- Pull-to-refresh para actualización de datos
- Scroll infinito para navegación fluida

### 💸 Sistema de Pagos

- Pagos automáticos entre tarjetas
- Cálculo inteligente de montos disponibles
- Lógica de negocio para transacciones seguras

### 💳 Gestión de Deudas

- Seguimiento de deudas pendientes
- Control total CRUD (Crear, Leer, Actualizar, Eliminar)
- Integración con el sistema de pagos

### 🔔 Recordatorios

- Sistema de recordatorios personalizables
- Persistencia local en base de datos SQLite
- Interfaz intuitiva para gestión

## Tecnologías Utilizadas

- **Flutter 3.35.4** - Framework de desarrollo
- **Dart 3.9.2** - Lenguaje de programación
- **SQLite** - Base de datos local
- **Material Design** - Sistema de diseño

## Compatibilidad

✅ **Huawei P50** (EMUI 14.2.0)  
✅ **Android 7.0+** (API 24+)  
✅ **Arquitecturas**: ARM64, ARMv7, x86_64

## Instalación

### Requisitos Previos

- Flutter SDK 3.35.4 o superior
- Android SDK con nivel de API 24+
- Dispositivo Android o emulador

### Instalación desde APK

1. Descarga el APK desde las releases
2. Habilita "Fuentes desconocidas" en tu dispositivo
3. Instala el APK
4. ¡Disfruta de tu app de finanzas!

### Desarrollo Local

```bash
# Clonar repositorio
git clone [URL_DEL_REPO]

# Instalar dependencias
flutter pub get

# Ejecutar en dispositivo conectado
flutter run

# Compilar APK
flutter build apk --split-per-abi
```

## Estructura del Proyecto

```
lib/
├── main.dart                 # Punto de entrada
├── models/                   # Modelos de datos
│   ├── tarjeta.dart         # Modelo de tarjetas
│   ├── gasto.dart           # Modelo de gastos
│   ├── deuda.dart           # Modelo de deudas
│   ├── pago.dart            # Modelo de pagos
│   └── recordatorio.dart    # Modelo de recordatorios
├── screens/                  # Pantallas de la app
│   ├── dashboard_screen.dart
│   ├── tarjetas_screen.dart
│   ├── gastos_screen.dart
│   ├── deudas_screen.dart
│   ├── pagos_screen.dart
│   └── recordatorios_screen.dart
├── services/                 # Lógica de negocio
│   ├── finanzas_service.dart # Servicio principal
│   └── database_helper.dart  # Gestión de base de datos
└── utils/                    # Utilidades
    └── date_utils.dart       # Utilidades de fecha
```

## Características Técnicas

### Arquitectura

- **Patrón Singleton** para servicios globales
- **Programación Asíncrona** con async/await
- **Gestión de Estado** con StatefulWidget y FutureBuilder
- **Base de Datos Local** con SQLite

### Optimizaciones

- **Tree-shaking** de iconos para reducir tamaño
- **Split APK** por arquitectura para optimización
- **Lazy Loading** de datos
- **Gestión eficiente de memoria**

## Versión

**1.0.0+1** - Versión estable para producción

## Desarrollado Para

Este proyecto fue especialmente optimizado para dispositivos Huawei P50 y sistemas EMUI, garantizando máxima compatibilidad y rendimiento.
