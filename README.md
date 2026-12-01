<!-- mobile-factory:hero -->
<div align="center">
  <h1>Ensayo Seguro</h1>
  <p>Bitácora privada para planificar, practicar y evaluar simulacros familiares con Flutter y MobileLab SQLite.</p>
  <p>
    <a href="https://github.com/GianSandoval5/flutter-ensayo-seguro/actions/workflows/ci.yml"><img alt="CI" src="https://github.com/GianSandoval5/flutter-ensayo-seguro/actions/workflows/ci.yml/badge.svg?branch=main"></a>
    <a href="LICENSE"><img alt="MIT" src="https://img.shields.io/badge/license-MIT-245e57?style=flat-square"></a>
    <img alt="Framework" src="https://img.shields.io/badge/framework-Flutter-245e57?style=flat-square">
  </p>
  <p><a href="CONTRIBUTING.md">Contribuir</a> · <a href="CODE_OF_CONDUCT.md">Código de conducta</a> · <a href="SECURITY.md">Seguridad</a> · <a href="LICENSE">Licencia</a></p>
</div>

<div align="center">

# 🧭 Ensayo Seguro

**Practica, observa y mejora en familia.**

[![Flutter](https://img.shields.io/badge/Flutter-3.50-02569B?logo=flutter)](https://flutter.dev)
[![CI](https://github.com/GianSandoval5/flutter-ensayo-seguro/actions/workflows/ci.yml/badge.svg)](https://github.com/GianSandoval5/flutter-ensayo-seguro/actions/workflows/ci.yml)
[![Licencia MIT](https://img.shields.io/badge/licencia-MIT-2D8A69.svg)](LICENSE)

[Funcionalidades](#funcionalidades) · [Instalación](#instalación-desde-cero) · [MobileLab](#mobilelab-data-api) · [Arquitectura](#arquitectura) · [Pruebas](#calidad-y-pruebas) · [Seguridad](SECURITY.md)

</div>

Ensayo Seguro es una bitácora móvil privada para planificar, practicar y evaluar simulacros familiares. Ayuda a acordar una ruta y un punto de reunión, asignar responsabilidades, registrar el tiempo observado y convertir la retrospectiva en una mejora concreta.

La app **no detecta emergencias, no envía alertas y no certifica seguridad**. Durante un evento real se deben seguir las indicaciones de INDECI y las autoridades. El enfoque de práctica y evaluación se inspira en el [Plan Familiar de Emergencia de INDECI](https://www.gob.pe/institucion/indeci/campa%C3%B1as/44185-plan-familiar-de-emergencia) y su guía para [organizar un simulacro familiar](https://www.gob.pe/10249-como-organizar-un-simulacro-familiar).

## Funcionalidades

- Tablero adaptable con próximos simulacros, carga, vacío, error y reintento.
- Alta y edición con validación de peligro, ruta, punto de reunión y fecha.
- Detalle del ejercicio con roles familiares y lista de preparación.
- Ejecución asistida: tiempo observado, qué funcionó y siguiente mejora.
- Historial y métricas locales sin puntuaciones ni certificaciones.
- CRUD persistente sobre SQLite local mediante HTTP y [MobileLab](https://github.com/GianSandoval5/MobileLab).
- Semillas 100 % sintéticas claramente marcadas.

## Pantallas

La versión 1.0 incluye seis pantallas: tablero, formulario del simulacro, detalle, formulario de rol, evaluación y aprendizajes. La imagen de difusión se genera a partir del producto; no se presentan capturas de un dispositivo real como si lo fueran.

## Stack y versiones verificadas

| Componente | Versión/contrato |
|---|---|
| Flutter | 3.50.x estable |
| Dart | 3.14.x |
| MobileLab | 1.1.0 |
| HTTP | `http ^1.6.0` |
| Android | APK debug mediante `flutter build apk --debug` |

## Instalación desde cero

Requiere Flutter estable, Android SDK/JDK compatibles, Python 3 y MobileLab 1.1.0.

```bash
git clone https://github.com/GianSandoval5/flutter-ensayo-seguro.git
cd flutter-ensayo-seguro
flutter pub get
```

Instala el CLI siguiendo el [README oficial de MobileLab](https://github.com/GianSandoval5/MobileLab), comprueba `mobilelab --version` y arranca el sandbox desde la raíz:

```bash
mobilelab start --headless
flutter run
```

MobileLab debe permanecer ejecutándose. No hay cuenta, URL cloud ni backend remoto conectado.

## MobileLab Data API

`mobilelab.yaml` fija el proceso local y `mobilelab/data.yaml` declara únicamente `/api/family-drills`. MobileLab persiste su CRUD en SQLite; la aplicación usa `GET`, `PUT` y `DELETE` HTTP normales. Los SDK de eventos no son clientes de datos y no son necesarios aquí.

| Entorno | URL base |
|---|---|
| Android Emulator | `http://10.0.2.2:4566` |
| iOS Simulator / escritorio | `http://127.0.0.1:4566` |
| Dispositivo físico | `http://IP_DE_TU_EQUIPO:4566` |

Sobrescribe la URL sin editar código:

```bash
flutter run --dart-define=MOBILELAB_URL=http://192.168.1.20:4566
```

MobileLab es un **sandbox de desarrollo y CI**. No debe exponerse a Internet ni recibir información real. Los archivos `.db`, `.db-*`, `.state.json`, claves y variables sensibles están excluidos.

## Calidad y pruebas

```bash
dart format --output=none --set-exit-if-changed lib test tool
flutter analyze
flutter test --coverage
flutter build apk --debug
python3 scripts/verify_mobilelab.py
```

La última orden levanta un entorno temporal, ejecuta el adaptador Dart contra MobileLab real, reinicia el servicio y confirma que roles y retrospectiva sobrevivieron en SQLite. Las pruebas unitarias normales usan HTTP simulado y no dependen de un backend.

## Arquitectura

```text
lib/features/drills/
├── domain/        # entidades, reglas y contrato DrillRepository
├── data/          # DTO y adaptador HTTP MobileLab inyectable
└── presentation/  # estado y seis pantallas
```

`main.dart` realiza la inyección. Esta separación permite cambiar el sandbox sin tocar reglas ni interfaz. La [guía de integración remota](docs/integracion-remota.md) explica el reemplazo responsable.

## Límites reales

- No funciona sin el proceso local de MobileLab durante desarrollo.
- No sincroniza entre dispositivos, no autentica usuarios y no cifra datos de un backend.
- No ofrece ubicación, llamadas SOS, alarmas ni instrucciones específicas para un peligro.
- Los tiempos son observaciones manuales; no representan una evaluación oficial.

## Hoja de ruta

- Exportación manual de un resumen sin datos sensibles.
- Recordatorios locales opcionales y accesibles.
- Perfiles de accesibilidad para adaptar roles, tras revisión especializada.

## Comunidad y licencia

Consulta [CONTRIBUTING.md](CONTRIBUTING.md), [CODE_OF_CONDUCT.md](CODE_OF_CONDUCT.md), [SECURITY.md](SECURITY.md), [CHANGELOG.md](CHANGELOG.md) y [avisos de terceros](THIRD_PARTY_NOTICES.md). El código original se distribuye con licencia [MIT](LICENSE).

Creado por **Gian Sandoval — Arquitecto Mobile**.

- GitHub: https://github.com/GianSandoval5
- LinkedIn: https://www.linkedin.com/in/giansandoval/
- Web: https://giansandoval.com

Si el proyecto te resulta útil, una ⭐ ayuda a que más personas lo descubran.


## Conecta con Gian Sandoval

Si este proyecto te sirve, deja una ⭐ en el repositorio para apoyar la serie de proyectos abiertos.

- GitHub: https://github.com/GianSandoval5
- LinkedIn: https://www.linkedin.com/in/giansandoval/
- Web: https://giansandoval.com

**Gian Sandoval — Arquitecto Mobile**
