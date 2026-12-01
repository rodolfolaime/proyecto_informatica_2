# Requisitos y comprobaciones del integrador

Fuente: documento 2026-Requisitos-Trabajo-Final-INFO2-Preliminar, páginas 1–3, Tema 2, y consignas TP8 (POO) y TP9 (Cálculo Numérico). Estado «en código» no equivale a validación física ni aprobación docente.

| Requisito | Ubicación |
|---|---|
| Sensor | EstacionDHT22.ino, leerSensorAmbiental |
| LED | actualizarLucesDeEstado |
| Bidireccional | enviarMedicionPorSerial, recibirComandosPorSerial, ejecutarComandoRecibido; PDE enviarComandoArduino, recibirDatosArduino |
| Interfaz | setup, draw, mousePressed, dibujar... |
| Máquina de estados Arduino | ControlAmbiental.h y actualizarEstadoAmbiental en .cpp |
| Máquina de estados PC | EstadoAplicacion y actualizarEstadoAplicacion en PDE |
| Herencia (aplicación TP8) | Sensor.h/.cpp: SensorTemperatura y SensorHumedad heredan de Sensor; sin polimorfismo |
| Clases propias | Sensor y derivadas, ControlAmbiental; Medicion, HistorialAmbiental, AnalisisAmbiental |
| Archivos append | HistorialAmbiental.java, agregarLinea con FileWriter(archivo,true) |
| Recuperación | recuperarMediciones, recuperarEventos |
| Contenedores | ArrayList<Medicion>, ArrayList<String>; struct MedicionAmbiental; array comandoRecibido |
| Bibliotecas propias | Arduino .h/.cpp; Java JAR y fuentes. Consultar si exige empaquetado instalable Arduino |
| Cálculo | AnalisisAmbiental.java, Newton-Raphson |
| Documentación | Encabezados de funciones y README |
| Git | Pendiente: publicar esta versión en repositorio grupal registrado y hacer commits reales |
| Avances y defensa | Responsabilidad del grupo, evaluación individual |

## Pruebas realizadas

Ver Pruebas/RESULTADOS_*.txt. Java 17 compilado, 6100 raíces por residuo, entradas erróneas, parseo, append, recuperar datos. C++ compilado con g++ y sustitutos de Arduino, DHT, LCD y EEPROM; herencia, estados, SET válido e inválido, pulsador, histéresis, EEPROM y sensor inválido. PDE compilado como Java con API simulada; no es ejecución ni render real. No se comprobó memoria AVR, dependencias físicas, drivers ni tamaño real en el monitor.

## Pruebas físicas que deben hacer ambos antes de rendir

- [ ] Cargar sketch en Arduino IDE, comprobar memoria indicada por IDE y arranque.
- [ ] Confirmar LCD, T/H, LED verde y aviso amarillo cerca de límite.
- [ ] Abrir Processing, conectar COM y comprobar recepción cada 2,5 s.
- [ ] Modificar un límite debajo de la lectura; confirmar rojo intermitente y estado ALERTA.
- [ ] Presionar pulsador; comprobar rojo fijo y evento, sin eliminar la condición de alarma.
- [ ] Volver a subir límites y comprobar salida de alerta con histéresis.
- [ ] Reiniciar Arduino y comprobar límites recuperados; cerrar y abrir Processing, comprobar append.
- [ ] Desconectar comunicación manteniendo alimentación del UNO si es posible, confirmar supervisión local y PC sin datos; reconectar.
- [ ] Comparar cálculo de punto de rocío con caso de referencia. Cambiar temperatura de superficie manual, comprobar mensajes. No mojar el sensor.
- [ ] Revisar requisitos con docente y actualizar GitHub con commits descriptivos. No alterar ni borrar repositorios del TP7.

## Mensajería y panel 2.2
- [ ] Enviar un mensaje de 32 caracteres; verificar las dos filas del LCD y MSG_OK.
- [ ] Esperar dos mediciones mientras el texto permanece; verificar actualización de datos y LED.
- [ ] Pulsar y comprobar RESP,LEIDO y retorno al LCD ambiental.
- [ ] Con alarma activa, confirmar mensaje y después reconocer alarma con otra pulsación.
- [ ] Revisar eventos de envío, recepción y confirmación en CSV; cerrar y reabrir.
- [ ] Verificar reinicio y desconexión sin falsa confirmación humana.

- [ ] Comprobar que solo aparecen PANEL e HISTORIAL y que todos los controles caben en la pantalla.
- [ ] Verificar que las gráficas se actualizan en PANEL y que HISTORIAL conserva registros al volver a abrir Processing.

## TP8 y TP9

El TP8 se entrega por separado con sus sensores simulados, sensor real, clase Led, cronómetro y esquema. En AMBIENT se aplica la herencia a la adquisición real; no se añaden simulaciones. Confirmar con el docente si requiere reutilizar otras clases. El TP9 permite Processing (Java); Newton-Raphson se conserva. Preparar entrega separada con ejemplo C/C++, análisis de alternativas, pruebas y conclusiones. No se han entregado ni publicado esos TP.
