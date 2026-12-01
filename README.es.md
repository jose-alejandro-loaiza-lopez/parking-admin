# Parking Admin

[**English**](README.md) | [Español](README.es.md)

Aplicación móvil Flutter para la administración de un parqueadero. Registra el
ingreso y la salida de vehículos, calcula automáticamente el cobro según el tipo
de vehículo, genera facturas y ofrece reportes de ingresos.

Funciona **100% offline**: toda la información se guarda localmente en una base
de datos SQLite en el dispositivo, sin servidores ni conexión a internet.

## Características

### Activos (pantalla principal)
- Panel con métricas del día: vehículos activos, completados hoy e ingreso del día.
- Lista de vehículos actualmente estacionados con el tiempo transcurrido en vivo.
- Búsqueda por placa, conductor o cédula.
- Botón **Registrar ingreso** y acceso directo a procesar la salida tocando un vehículo.

### Registrar ingreso (check-in)
- Selección del tipo de vehículo (con opción de crear uno nuevo al vuelo).
- Datos del conductor: nombre (obligatorio), cédula y placa opcionales.

### Procesar salida (check-out)
- Calcula el valor a pagar automáticamente según el tipo de cobro del vehículo.
- Muestra el resumen y genera una **factura**.

### Historial
- Lista de registros filtrada por rango de fechas (por defecto, el día actual).
- Búsqueda por texto.
- Ver la factura de un registro y eliminarlo.

### Reportes
- Rango de fechas configurable (por defecto, el mes actual).
- Ingresos totales y número de vehículos atendidos.
- Desglose de ingresos y cantidad por tipo de vehículo.

### Configuración (Ajustes)
- **Tipos de vehículo**: administrar tipos y tarifas (crear, editar, eliminar).
- **Tema**: claro u oscuro (se recuerda entre sesiones).
- **Exportar respaldo**: en JSON (recomendado) o CSV, con todo el historial o un rango personalizado; comparte el archivo.
- **Importar respaldo**: restaura datos desde JSON o CSV antiguo sin duplicar registros existentes.
- **Borrar todos los registros**: requiere escribir `confirmar` para confirmar.

## Tipos de cobro

Cada tipo de vehículo define cómo se calcula el valor:

| Tipo de cobro | `pricing_type` | Cálculo |
| --- | --- | --- |
| Por hora | `per_hour` | Horas redondeadas hacia arriba × tarifa |
| Por minuto | `per_minute` | Minutos transcurridos × tarifa |
| Por día | `per_day` | Días redondeados hacia arriba × tarifa |
| Tarifa única | `flat_rate` | Tarifa fija, sin importar el tiempo |

### Tipos de vehículo por defecto

| Nombre | Cobro | Tarifa |
| --- | --- | --- |
| Bicicleta | Tarifa única | $2.000 |
| Moto | Por hora | $3.000 |
| Carro | Por hora | $5.000 |

Los valores monetarios se formatean en pesos colombianos (`es_CO`, sin decimales).

## Requisitos

- [Flutter SDK](https://docs.flutter.dev/get-started/install) `3.47` o superior (Dart `^3.12.2`).
- Android Studio / SDK de Android para ejecutar en un dispositivo o emulador.

## Instalación y uso

```bash
# Instalar dependencias
flutter pub get

# Ejecutar en un dispositivo o emulador conectado
flutter run

# Compilar APK de release
flutter build apk --release

# Ejecutar las pruebas
flutter test
```

## Arquitectura

El proyecto sigue una arquitectura por capas con dependencias dirigidas hacia el
dominio:

| Capa | Responsabilidad |
| --- | --- |
| `core` | Utilidades transversales: constantes, errores tipados, `Result<T>`, reloj, formateadores, temas y composición de dependencias. |
| `domain` | Entidades inmutables, contratos de repositorio, servicios de negocio y casos de uso. No conoce Flutter ni SQLite. |
| `data` | Implementaciones de los contratos: SQLite, mappers, adaptador CSV y decorador de caché. |
| `presentation` | Controladores (`ChangeNotifier`), pantallas y widgets. Solo hablan con casos de uso. |

Patrones aplicados:

- **Repository**: el dominio depende de interfaces; `data` provee las implementaciones.
- **Use Case / Interactor**: una clase por operación (`RegisterCheckIn`, `ProcessCheckOut`, `GetDashboard`, `GetReport`, etc.).
- **Strategy + Factory**: cada forma de cobro encapsula su fórmula (`PerHour`, `PerMinute`, `PerDay`, `FlatRate`) y la fábrica resuelve la estrategia.
- **MVVM / Observer**: controladores con `ChangeNotifier` expuestos a las pantallas con `ListenableBuilder`.
- **Composition Root + InheritedWidget**: `AppDependencies` cablea todo y `AppScope` lo entrega al árbol de widgets.
- **Decorator**: `CachedVehicleTypeRepository` mantiene el catálogo en memoria y lo invalida al escribir.
- **Adapter**: los codecs JSON y CSV aíslan el formato de respaldo del resto de la aplicación; un registro de codecs detecta el formato al importar.

Optimización de lecturas: el panel carga activos, catálogo y totales del día en
paralelo; el reporte usa una sola consulta agregada; el historial lee registros y
catálogo en paralelo; la importación reutiliza el catálogo con una sola lectura y
hace inserciones en lote. La búsqueda y el filtrado se resuelven en memoria.

> Para una evaluación detallada de la arquitectura, patrones y estado de optimización, consulta la [Revisión Arquitectónica (ARCHITECTURE_REVIEW.md)](ARCHITECTURE_REVIEW.md).

## Estructura del proyecto

```
lib/
├── main.dart                        # Punto de entrada y arranque de la app
├── app.dart                         # MaterialApp, tema y navegación principal
├── core/
│   ├── constants/app_constants.dart # Nombre, versión de BD y tipos por defecto
│   ├── di/app_dependencies.dart     # Composition root: repositorios y casos de uso
│   ├── di/app_scope.dart            # Acceso a las dependencias desde los widgets
│   ├── error/app_exception.dart     # Jerarquía de errores tipados
│   ├── result/result.dart           # Result<T>: Success / Failure
│   ├── theme/app_theme.dart         # Temas claro y oscuro
│   └── utils/                       # Clock y formateadores de moneda/fecha/duración
├── domain/
│   ├── entities/                    # Modelos inmutables del negocio
│   ├── repositories/                # Contratos de persistencia
│   ├── services/                    # Precios (Strategy + Factory) y heurística de tipo
│   └── usecases/                    # Un caso de uso por operación
├── data/
│   ├── local/                       # AppDatabase y DAOs SQLite
│   ├── mappers/                     # Conversión entidad ↔ fila
│   ├── repositories/                # Implementaciones y decorador de caché
│   └── backup/                      # Codecs JSON y CSV (compatibilidad)
└── presentation/
    ├── controllers/                 # ChangeNotifier por pantalla
    ├── screens/                     # Pantallas de la aplicación
    ├── theme/                       # Mapeo AppThemeMode → ThemeMode
    └── widgets/                     # Componentes reutilizables
```

## Pruebas

Las pruebas usan dobles escritos a mano (sin paquetes de mocking) y un
`TestHarness` que cablea las dependencias reales sobre repositorios en memoria.

```
test/
├── core/            # Formateadores
├── data/            # Mappers, codec CSV y caché
├── domain/          # Entidades, servicios y casos de uso
├── presentation/    # Controladores
├── widget/          # Pantallas y navegación
├── fakes/           # Repositorios falsos en memoria
└── support/         # TestHarness con dependencias cableadas
```

Cubren, entre otros: cálculo de tarifas, detección de tipo por placa, registro de
ingreso, procesamiento de salida, panel, historial, reportes, exportación e
importación de respaldos, caché del catálogo, mapeo de filas y los flujos
principales de la interfaz.

## Base de datos

SQLite con dos tablas (versión de esquema `2`):

- `vehicle_types`: `id`, `name`, `pricing_type`, `price`, `is_custom`, `is_default`.
- `parking_records`: `id`, `vehicle_type_id`, `plate`, `person_name`, `cedula`,
  `check_in`, `check_out`, `total_amount`, `is_active`.

## Respaldos

Al exportar se puede elegir entre dos formatos:

- **JSON** (recomendado): conserva tipos nativos y estructura versionada.

  ```json
  {
    "format": "parking-admin_backup",
    "schemaVersion": 2,
    "exportedAt": "2026-11-26T10:00:00.000",
    "vehicleTypes": [],
    "records": []
  }
  ```

- **CSV**: formato legible en hojas de cálculo, compatible con los respaldos de
  versiones anteriores.

Al importar, el formato se detecta automáticamente por el contenido, por lo que
siguen siendo válidos los archivos CSV exportados antes de este cambio. En ambos
casos la importación reutiliza los tipos de vehículo existentes por nombre y
evita duplicar registros.

## Dependencias principales

| Paquete | Uso |
| --- | --- |
| `sqflite` | Base de datos SQLite local |
| `material_ui` | Biblioteca de Material Design 3 |
| `path_provider` | Rutas de almacenamiento del dispositivo |
| `shared_preferences` | Persistencia de preferencias (tema) |
| `intl` | Formato de moneda y fechas |
| `csv` | Codificación/decodificación de respaldos |
| `share_plus` | Compartir el archivo CSV exportado |
| `file_picker` | Seleccionar el archivo CSV a importar |

## Licencia

Proyecto privado. Todos los derechos reservados.

