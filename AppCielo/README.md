# AppCielo

Aplicación nativa iOS (SwiftUI, iOS 17+) de astronomía en cámara en tiempo real, 100% offline.

## Características

- **Cámara en vivo con telemetría:** muestra grados de inclinación (`Alt`), azimut y dirección cardinal (`N`, `NE`, `E`, `SE`, `S`, `SO`, `O`, `NO`) y distancia del objeto celeste enfocado.
- **Identificación en tiempo real:** constelaciones (20+ constelaciones reales con coordenadas J2000), trayectoria y salida de la Luna (efemérides offline basadas en Meeus) y radiantes de lluvias de estrellas activas.
- **Zoom sincronizado:** pellizco y botones rápidos (`1x`, `2x`, `3x`, `5x`) ajustando el campo de visión (`FOV`) para mantener el overlay alineado con el cielo real.
- **Catálogo con guía de flechas:** selección de constelación con flechas direccionales en pantalla hasta enfocarla (`< 6°`).
- **Calibración manual y control de hora:** ajuste fino de azimut/altitud con el dedo y simulación temporal (`-24h` a `+48h`).
- **100% sin internet:** catálogo estelar, efemérides lunares y lluvias de estrellas embebidos en la app.

## Estructura del proyecto

```text
AppCielo/
├── AppCielo.xcodeproj/
│   └── project.pbxproj
├── AppCielo/
│   ├── App/
│   │   ├── AppCieloApp.swift
│   │   └── Info.plist
│   ├── Assets.xcassets/
│   ├── Engine/
│   │   ├── AstronomyMath.swift
│   │   ├── StarCatalog.swift
│   │   ├── ConstellationCatalog.swift
│   │   ├── MoonEphemeris.swift
│   │   ├── MeteorShowerCatalog.swift
│   │   └── SkyProjector.swift
│   ├── Services/
│   │   ├── CameraManager.swift
│   │   ├── MotionLocationManager.swift
│   │   └── SkyViewModel.swift
│   └── Views/
│       ├── ContentView.swift
│       ├── CameraOverlayView.swift
│       ├── SkyHUDView.swift
│       ├── ConstellationCatalogView.swift
│       ├── GuideArrowView.swift
│       └── TimeCalibrationSheet.swift
└── scripts/
    └── instalar.sh
```

## Compilación e instalación en iPhone físico

```bash
chmod +x AppCielo/scripts/instalar.sh
APPCIELO_DEVICE_ID="<id-devicectl>" \
APPCIELO_DEVICE_UDID="<udid-hardware>" \
APPCIELO_TEAM_ID="<tu-team-id>" \
bash AppCielo/scripts/instalar.sh
```

Variables de entorno soportadas:

- `APPCIELO_DEVICE_ID`: identificador `devicectl` del dispositivo destino (auto-detecta el primer iPhone disponible si se omite).
- `APPCIELO_DEVICE_UDID`: UDID hardware del dispositivo destino (auto-detectado si se omite).
- `APPCIELO_TEAM_ID`: Team ID de firma Apple.
- `APPCIELO_CONFIGURATION`: `Debug` (por defecto) o `Release`.
