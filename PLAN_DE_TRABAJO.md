# Plan de Trabajo: App de Astronomía en Cámara para iPhone

**Plataforma:** Exclusiva para iPhone (desarrollo nativo en iOS).  
**Objetivo:** Ver el cielo en vivo con la cámara del iPhone para identificar constelaciones, saber dónde ocurrirán lluvias de estrellas y ubicar por dónde saldrá la Luna, con datos en pantalla y funcionamiento sin internet.

---

## Requisitos obligatorios

1. **Cámara con datos en vivo:** Mostrar en pantalla los grados de inclinación, dirección cardinal y distancia del objeto enfocado.
2. **Identificación en tiempo real:** Reconocer y dibujar sobre la cámara las constelaciones, la trayectoria y punto de salida de la Luna, y la zona donde se originan las lluvias de estrellas activas.
3. **Catálogo con guía de flechas:** Lista de constelaciones donde, al elegir una, aparezcan flechas en pantalla indicando hacia dónde girar o inclinar el iPhone hasta enfocarla.
4. **Zoom sincronizado:** Permitir acercar y alejar la cámara (con pellizco o botones) ajustando automáticamente el tamaño y posición de las líneas y nombres para que siempre coincidan con el cielo real.
5. **Filtros activables:** Botones rápidos para encender o apagar por separado constelaciones, lluvias de estrellas, Luna y datos de grados.
6. **Calibración y reloj:** Ajuste manual con el dedo por si la brújula del iPhone se desvía, y control de hora para adelantar el tiempo y ver futuras posiciones.
7. **Uso sin internet:** Catálogo y cálculos guardados dentro del teléfono para usar la app en zonas oscuras sin señal.

---

## Fases de trabajo (6 semanas estimadas)

- **Semana 1 – Diseño de pantallas:** Definir la vista de cámara, botones de zoom, menú de filtros y catálogo de constelaciones. *Entregable:* Diseño aprobado antes de programar.
- **Semanas 2 a 3 – Sensores y cálculos:** Conectar la cámara, GPS, brújula y sensores de movimiento del iPhone con la base de datos astronómica local. *Entregable:* Versión interna que calcula y muestra posiciones reales según ubicación y hora.
- **Semanas 4 a 5 – Funciones visuales completas:** Programar las flechas guía del catálogo, el zoom sincronizado, los interruptores de capas, la calibración manual y el control de hora. *Entregable:* App instalada en tu iPhone mediante TestFlight para pruebas.
- **Semana 6 – Pruebas nocturnas y cierre:** Probar de noche en exteriores, corregir desalineaciones y entregar el proyecto terminado. *Entregable:* Código fuente completo, app lista en tu iPhone y guía breve de uso.

---

## Criterios para aprobar la entrega

- La cámara no se traba y responde fluido al mover el iPhone.
- Al hacer zoom, las líneas de constelaciones no se despegan de las estrellas reales.
- Las flechas del catálogo guían con precisión hasta la constelación elegida.
- Cada capa se enciende y apaga al instante.
- Todo funciona en modo avión (sin internet).

---

## Validación del documento

- Requisitos solicitados (cámara con grados/distancia, constelaciones, Luna, lluvias de estrellas, catálogo con flechas, zoom, filtros y plataforma iPhone): **Cubiertos**.
- Presupuesto, fecha exacta de inicio y versión mínima de iOS a soportar: **PENDIENTE** (definir con el desarrollador al cotizar).
