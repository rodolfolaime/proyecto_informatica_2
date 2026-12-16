# AMBIENT - Sistema de supervisión ambiental

**Trabajo Final - Informática II - 2026**

UTN - Facultad Regional Mendoza  
Ingeniería en Telecomunicaciones

**Integrantes:**
- Rodolfo Laime
- Romina Olivera

## Descripción del proyecto

AMBIENT es un sistema de supervisión ambiental que permite medir la temperatura y la humedad mediante Arduino UNO y visualizar los datos en una aplicación desarrollada en Processing.

El sistema permite configurar límites de temperatura y humedad, generar alarmas y evaluar el riesgo de condensación mediante el cálculo del punto de rocío.

## Componentes utilizados

- Arduino UNO.
- Sensor DHT22.
- Pantalla LCD I2C de 16x2.
- Tres LEDs indicadores.
- Pulsador.
- Resistencias y cables de conexión.

## Funcionamiento

### Arduino

- Lectura de temperatura y humedad.
- Cálculo del punto de rocío.
- Evaluación de estados y alarmas.
- Visualización de datos en la pantalla LCD.
- Cambio de pantalla mediante un pulsador.
- Almacenamiento de los límites en EEPROM.
- Comunicación bidireccional con Processing.

### Processing

- Visualización de las mediciones y alarmas.
- Configuración de los límites de temperatura y humedad.
- Configuración de la temperatura de superficie y del intervalo de medición.
- Representación gráfica de las últimas 60 mediciones mediante una lista simplemente enlazada.
- Registro y recuperación de mediciones mediante archivos CSV.
- Registro de eventos y cambios de configuración.

## Estructura del repositorio

- `Arduino/Ambient`: código principal de Arduino y clases propias Sensor y Control.
- `Processing/AmbientPC`: aplicación gráfica.
- `Processing/LibAmbient`: código de la librería propia para el manejo de archivos CSV.
- `Diagramas`: documentación gráfica del sistema.

## Instrucciones de ejecución

1. Realizar las conexiones de los componentes.
2. Abrir `Ambient.ino` en Arduino IDE.
3. Instalar las bibliotecas necesarias para el DHT22 y la pantalla LCD I2C.
4. Cargar el programa en Arduino UNO.
5. Abrir `AmbientPC.pde` en Processing, en modo Java.
6. Verificar que el puerto COM configurado corresponda al Arduino conectado.
7. Cerrar el monitor serie de Arduino y ejecutar Processing.

La comunicación serie se realiza a 9600 baudios.

## Desarrollo

El proyecto fue desarrollado de manera conjunta. Durante la reestructuración del código se trabajó de forma local mediante reuniones virtuales y posteriormente se incorporaron los cambios al repositorio.
