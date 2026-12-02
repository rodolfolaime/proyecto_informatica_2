# AMBIENT – Sistema de supervisión ambiental

## Trabajo Final – Informática II

**Universidad:** UTN – Facultad Regional Mendoza  
**Carrera:** Ingeniería en Telecomunicaciones  
**Ciclo lectivo:** 2026

### Integrantes

- Rodolfo Laime
- Romina Olivera

## Descripción del proyecto

AMBIENT es un sistema de supervisión ambiental desarrollado mediante Arduino UNO y Processing, que permite medir, visualizar y registrar la temperatura y humedad de un ambiente.

El sistema cuenta con comunicación bidireccional entre Arduino y la computadora, configuración de límites de alarma, señalización mediante LEDs, visualización en pantalla LCD y almacenamiento histórico de mediciones.

## Funcionalidades

- Medición de temperatura y humedad en tiempo real.
- Visualización de datos mediante pantalla LCD.
- Interfaz gráfica desarrollada en Processing.
- Comunicación serial bidireccional.
- Configuración de límites de temperatura y humedad.
- Sistema de advertencias y alarmas.
- Reconocimiento de alarmas.
- Almacenamiento de configuraciones en memoria EEPROM.
- Registro histórico de mediciones y eventos en archivos CSV.
- Gráficas de temperatura y humedad.
- Envío de mensajes desde la computadora hacia la pantalla LCD.
- Confirmación de lectura mediante pulsador.
- Cálculo del punto de rocío mediante el método Newton-Raphson.

## Componentes utilizados

- Arduino UNO.
- Sensor DHT22.
- Pantalla LCD I2C de 16 × 2.
- LED verde, amarillo y rojo.
- Resistencias de 220 Ω.
- Pulsador.
- Protoboard y cables de conexión.
- Cable USB.

## Conexiones

| Componente | Señal | Arduino UNO |
|---|---|---|
| DHT22 | DATA | D2 |
| DHT22 | VCC | 3.3 V |
| DHT22 | GND | GND |
| LCD I2C | SDA | A4 |
| LCD I2C | SCL | A5 |
| LCD I2C | VCC | 5 V |
| LCD I2C | GND | GND |
| LED verde | Señal | D4 |
| LED amarillo | Señal | D5 |
| LED rojo | Señal | D6 |
| Pulsador | Señal | D7 |

Los LEDs utilizan resistencias de 220 Ω. El pulsador se configura mediante INPUT_PULLUP y se conecta a GND. Todos los componentes comparten una masa común.

## Funcionamiento

Arduino realiza mediciones ambientales cada 2,5 segundos, evalúa los valores obtenidos y actualiza la pantalla LCD y los indicadores luminosos.

Las mediciones se transmiten a Processing mediante comunicación serial a 9600 baudios.

Desde la interfaz gráfica es posible visualizar los datos, modificar los límites de alarma, enviar mensajes y consultar el historial de mediciones.

### Estados del sistema

| Estado | Indicador |
|---|---|
| Iniciando | LED amarillo |
| Normal | LED verde |
| Advertencia | LED amarillo |
| Alerta | LED rojo intermitente |
| Alerta reconocida | LED rojo fijo |
| Error del sensor | LED rojo intermitente |

## Programación orientada a objetos

El proyecto utiliza clases propias para organizar el código y separar responsabilidades.

En Arduino se implementa una clase base Sensor, de la cual heredan SensorTemperatura y SensorHumedad. También se utiliza la clase ControlAmbiental para administrar los estados y límites del sistema.

En Processing se utiliza una biblioteca propia desarrollada en Java, integrada por las clases Medicion, HistorialAmbiental y AnalisisAmbiental.

## Cálculo numérico

Se implementa el método de Newton-Raphson para determinar el punto de rocío o escarcha a partir de la temperatura y humedad relativa del ambiente.

El resultado permite comparar la temperatura estimada de condensación con una temperatura superficial ingresada manualmente, proporcionando información sobre el posible riesgo de condensación.

## Estructura del repositorio

- **Arduino/**: código fuente y módulos propios del microcontrolador.
- **Processing/**: interfaz gráfica, biblioteca propia Java y archivo JAR.
- **README.md**: descripción general e instrucciones del proyecto.

## Bibliotecas utilizadas

### Arduino

- Wire
- LiquidCrystal_I2C
- DHT sensor library
- Adafruit Unified Sensor
- EEPROM

### Processing

- Processing Serial.
- Info2Ambiente: biblioteca propia del proyecto.

## Instrucciones de uso

1. Descargar el repositorio.
2. Abrir el archivo Arduino/EstacionDHT22/EstacionDHT22.ino mediante Arduino IDE.
3. Instalar las bibliotecas necesarias.
4. Seleccionar la placa Arduino UNO y el puerto correspondiente.
5. Cargar el programa en Arduino.
6. Cerrar el monitor serial.
7. Abrir Processing/PanelDHT22/PanelDHT22.pde mediante Processing en modo Java.
8. Seleccionar el puerto serial correspondiente.
9. Presionar el botón de conexión de la interfaz.

## Herramientas de desarrollo

- Arduino IDE.
- Processing.
- C++.
- Java.
- Git.
- GitHub.

## Conclusión

AMBIENT integra los conocimientos adquiridos durante la cursada de Informática II, aplicando programación estructurada, programación orientada a objetos, herencia, máquinas de estados, comunicación serial, manejo de archivos, bibliotecas propias y cálculo numérico.

## Diagramas funcionales

### Diagrama general del sistema

![Diagrama general](Diagramas/01_Diagrama_general.png)

### Diagrama funcional de Arduino

![Diagrama Arduino](Diagramas/02_Diagrama_Arduino.png)

### Diagrama funcional de Processing

![Diagrama Processing](Diagramas/03_Diagrama_Processing.png)

