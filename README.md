# Alarma MCU

App iOS para controlar un módulo NodeMCU vía WiFi. Permite configurar y gestionar alarmas directamente desde el teléfono, sin necesidad de tocar el hardware una vez conectado a la red.

## Pantallas

1. **Configuración de IP** — El usuario ingresa la dirección IP local del NodeMCU. Valida el formato y guarda la IP para la sesión.
2. **Verificación de conexión** — Intenta conectarse al endpoint `/estado` del dispositivo. Muestra el estado en tiempo real (conectando, conectado, error, timeout) con hasta 3 reintentos automáticos.
3. **Gestión de alarmas** — Lista las alarmas creadas con su nombre y hora. Permite activar/desactivar con un toggle y eliminar deslizando. El botón + abre un formulario para agregar nuevas alarmas.

## Tecnologías

- **Swift + SwiftUI** — Desarrollo iOS nativo
- **URLSession** — Comunicación HTTP con el NodeMCU
- **EnvironmentObject** — Compartir la IP entre pantallas

## API del NodeMCU esperada

| Método | Endpoint | Descripción |
|--------|----------|-------------|
| `GET`  | `/estado` | Devuelve `OK` si el dispositivo está activo |
| `POST` | `/agregar` | Registra una nueva alarma (JSON) |
| `PUT`  | `/estado/{id}` | Activa o desactiva una alarma |
| `DELETE` | `/eliminar/{id}` | Elimina una alarma |

## Requisitos

- Xcode 15+
- iOS 16+
- NodeMCU conectado a la misma red WiFi que el iPhone

## Cómo ejecutar

1. Abre `Alarma MCU.xcodeproj` en Xcode
2. Selecciona un simulador o dispositivo físico
3. Compila y ejecuta con `Cmd + R`
4. Ingresa la IP de tu NodeMCU en la primera pantalla
