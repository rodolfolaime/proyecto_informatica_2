# Arduino UNO — AMBIENT 2.3

Abrir `EstacionDHT22/EstacionDHT22.ino`. Mantener los seis archivos .h/.cpp en la misma carpeta. Sensor.h y Sensor.cpp incorporan herencia; ControlAmbiental y ConfiguracionEEPROM conservan su lógica. Son los módulos propios reutilizables de Arduino; si la cátedra exige instalarlos como biblioteca independiente con library.properties, consultar ese formato.

## Conexiones

| Componente | Señal | Arduino UNO |
|---|---|---|
| DHT22 | DATA | D2 |
| DHT22 | VCC / GND | 3,3 V / GND (igual al montaje previo) |
| LCD I2C 0x27 | SDA / SCL | A4 / A5 |
| LCD I2C | VCC / GND | 5 V / GND |
| LED verde | ánodo mediante resistencia 220 Ω | D4 |
| LED amarillo | ánodo mediante resistencia 220 Ω | D5 |
| LED rojo | ánodo mediante resistencia 220 Ω | D6 |
| Tres LED | cátodos | GND |
| Pulsador | un contacto / otro contacto | D7 / GND |

Si el DHT22 es desnudo y no tiene pull-up integrado, conservar una resistencia de 4,7–10 kΩ de DATA a 3,3 V. Verificar el pinout de tu módulo, no asumir por color del cable. En el pulsador de cuatro patas usar contactos que se unen al presionarlo; no unir las dos patas de un mismo contacto. Masa común. Desconectar USB/alimentación antes de cambiar cables. IR y RGB no se utilizan en este programa; no hace falta modificar el cableado actual para actualizar a 2.3. No conectar la LCD I2C a los pines de la ESP32, este proyecto es para UNO.

## Estados

INICIANDO: amarillo; NORMAL: verde; ADVERTENCIA: amarillo; ALERTA: rojo intermitente hasta reconocimiento y fijo después; ERROR_SENSOR: rojo intermitente (LCD ERROR). Advertencia a 2 °C o 10 puntos porcentuales del límite; alarma al superar cualquiera. Histéresis de 0,5 °C y 2 puntos porcentuales: evita oscilaciones cerca del umbral. Reconocer no apaga la alarma. El microcontrolador sigue supervisando sin PC si conserva alimentación.

## Protocolo (9600 baudios)

- Arduino -> PC: `READY,AMBIENT2`, `DATA,1,26.0,60.0,NORMAL,30,75`, `EVENT,CONFIG,LIMITES_GUARDADOS`, `EVENT,ALARMA,RECONOCIDA`, `ERR,...`.
- PC -> Arduino: `SET,30,75` y `ACK`, cada uno con salto de línea.
- `DATA` tiene siete campos: tipo, número, temperatura, humedad, estado, límite T, límite H. Ante sensor inválido, `NaN,NaN,ERROR`.

## Bibliotecas externas

Wire (I2C), LiquidCrystal_I2C, DHT de Adafruit, EEPROM (no volátil). No se usa Python ni librería de IR. Las bibliotecas externas no las desarrollamos nosotros; se usan por su interfaz pública.
