// AMBIENT 2.3 — Programa principal del Arduino UNO.
// Las bibliotecas externas permiten utilizar el sensor y la pantalla.
#include <Arduino.h>
#include <Wire.h>
#include <LiquidCrystal_I2C.h>
#include <DHT.h>
#include <math.h>
#include <stdlib.h>
#include <stdio.h>
#include <string.h>
#include "Sensor.h"
#include "ControlAmbiental.h"
#include "ConfiguracionEEPROM.h"

// Pines físicos: se conservan los del montaje AMBIENT 1.1.
const uint8_t PIN_SENSOR_DHT22 = 2;
const uint8_t PIN_LED_VERDE = 4;
const uint8_t PIN_LED_AMARILLO = 5;
const uint8_t PIN_LED_ROJO = 6;
const uint8_t PIN_PULSADOR = 7;
const unsigned long INTERVALO_MEDICION = 2500UL;
const unsigned long INTERVALO_REBOTE = 40UL;

// Objetos: cada uno representa un dispositivo o un controlador.
DHT sensorTemperaturaHumedad(PIN_SENSOR_DHT22, DHT22);
SensorTemperatura sensorTemperatura;
SensorHumedad sensorHumedad;
LiquidCrystal_I2C pantallaLCD(0x27, 16, 2);
ControlAmbiental controladorAmbiental;
MedicionAmbiental ultimaMedicion = {0, 0, false};
unsigned long tiempoUltimaMedicion = 0;
unsigned long numeroMedicion = 0;
bool lecturaPulsadorAnterior = HIGH;
bool estadoPulsadorEstable = HIGH;
unsigned long tiempoCambioPulsador = 0;
char comandoRecibido[37];
char mensajeRecibido[33];
bool mensajePendiente = false;
uint8_t longitudComando = 0;
bool descartarComando = false;

// Escribe una fila de 16 caracteres, rellenando los espacios que sobran.
void escribirFilaLCD(uint8_t fila, const char* texto) {
  pantallaLCD.setCursor(0, fila);
  uint8_t cantidadCaracteres = strlen(texto);
  for (uint8_t posicion = 0; posicion < 16; posicion++) {
    pantallaLCD.print(posicion < cantidadCaracteres ? texto[posicion] : ' ');
  }
}

// Presenta temperatura, humedad y estado sin menú ni parpadeo por lcd.clear().
void actualizarPantallaLCD() {
  if (mensajePendiente) {
    escribirFilaLCD(0, mensajeRecibido);
    escribirFilaLCD(1, strlen(mensajeRecibido) > 16 ? mensajeRecibido + 16 : "");
    return;
  }
  char primeraFila[17];
  if (ultimaMedicion.esValida) {
    char textoTemperatura[9], textoHumedad[9];
    dtostrf(ultimaMedicion.temperatura, 1, 1, textoTemperatura);
    dtostrf(ultimaMedicion.humedad, 1, 0, textoHumedad);
    snprintf(primeraFila, sizeof(primeraFila), "T:%.5s H:%.3s%%", textoTemperatura, textoHumedad);
    escribirFilaLCD(0, primeraFila);
  } else escribirFilaLCD(0, "SIN MEDICION");
  if (controladorAmbiental.estaAlarmaReconocida()) escribirFilaLCD(1, "ALERTA ATENDIDA");
  else escribirFilaLCD(1, controladorAmbiental.obtenerNombreEstado());
}

// Enciende un LED según el estado. Una alarma reconocida queda en rojo fijo.
void actualizarLucesDeEstado() {
  EstadoAmbiental estado = controladorAmbiental.obtenerEstado();
  bool faseParpadeo = (millis() / 500UL) % 2 == 0;
  digitalWrite(PIN_LED_VERDE, estado == NORMAL);
  digitalWrite(PIN_LED_AMARILLO, estado == ADVERTENCIA || estado == INICIANDO);
  digitalWrite(PIN_LED_ROJO, (estado == ALERTA &&
    (controladorAmbiental.estaAlarmaReconocida() || faseParpadeo)) ||
    (estado == ERROR_SENSOR && faseParpadeo));
}

// Envía una trama de siete campos separados por comas y terminada en salto de línea.
void enviarMedicionPorSerial() {
  Serial.print(F("DATA,"));
  Serial.print(numeroMedicion); Serial.print(',');
  if (ultimaMedicion.esValida) {
    Serial.print(ultimaMedicion.temperatura, 1); Serial.print(',');
    Serial.print(ultimaMedicion.humedad, 1);
  } else Serial.print(F("NaN,NaN"));
  Serial.print(','); Serial.print(controladorAmbiental.obtenerNombreEstado());
  Serial.print(','); Serial.print(controladorAmbiental.obtenerLimiteTemperatura());
  Serial.print(','); Serial.println(controladorAmbiental.obtenerLimiteHumedad());
}

// Adquiere una nueva lectura, evalúa sus límites y la comunica a la PC.
void leerSensorAmbiental() {
  sensorTemperatura.actualizar(sensorTemperaturaHumedad);
  sensorHumedad.actualizar(sensorTemperaturaHumedad);
  ultimaMedicion.temperatura = sensorTemperatura.leerMedicion();
  ultimaMedicion.humedad = sensorHumedad.leerMedicion();
  ultimaMedicion.esValida = isfinite(ultimaMedicion.temperatura) &&
    isfinite(ultimaMedicion.humedad) && ultimaMedicion.temperatura >= -40 &&
    ultimaMedicion.temperatura <= 80 && ultimaMedicion.humedad >= 0 && ultimaMedicion.humedad <= 100;
  numeroMedicion++;
  controladorAmbiental.actualizarEstadoAmbiental(ultimaMedicion);
  actualizarPantallaLCD();
  enviarMedicionPorSerial();
}

// Informa que alguien reconoció la alarma; no apaga la alarma ambiental.
void reconocerAlarmaActiva() {
  if (controladorAmbiental.reconocerAlarma()) {
    Serial.println(F("EVENT,ALARMA,RECONOCIDA"));
    actualizarPantallaLCD();
  } else Serial.println(F("ERR,SIN_ALARMA_PENDIENTE"));
}

// Confirma la lectura del mensaje y vuelve a mostrar el estado ambiental.
void confirmarMensaje() {
  mensajePendiente = false;
  Serial.println(F("RESP,LEIDO"));
  actualizarPantallaLCD();
}

// Antirrebote: acepta un cambio solo cuando permanece estable 40 ms.
void revisarPulsador() {
  bool lecturaActual = digitalRead(PIN_PULSADOR);
  if (lecturaActual != lecturaPulsadorAnterior) {
    tiempoCambioPulsador = millis();
    lecturaPulsadorAnterior = lecturaActual;
  }
  if (millis() - tiempoCambioPulsador >= INTERVALO_REBOTE && lecturaActual != estadoPulsadorEstable) {
    estadoPulsadorEstable = lecturaActual;
    // INPUT_PULLUP: presionado = LOW; liberado = HIGH.
    if (estadoPulsadorEstable == LOW) {
      if (mensajePendiente) confirmarMensaje();
      else if (controladorAmbiental.obtenerEstado() == ALERTA) reconocerAlarmaActiva();
    }
  }
}

// Interpreta las órdenes de Processing. SET,30,75 cambia ambos límites.
void ejecutarComandoRecibido(char* comando) {
  if (strncmp(comando, "MSG,", 4) == 0) {
    const char* texto = comando + 4;
    if (strlen(texto) == 0 || strlen(texto) > 32) {
      Serial.println(F("ERR,MSG_FORMATO")); return;
    }
    for (uint8_t i = 0; texto[i]; i++) {
      if (texto[i] < 32 || texto[i] > 126 || texto[i] == ',' || texto[i] == '"') {
        Serial.println(F("ERR,MSG_FORMATO")); return;
      }
    }
    if (mensajePendiente) { Serial.println(F("ERR,MSG_OCUPADO")); return; }
    strcpy(mensajeRecibido, texto);
    mensajePendiente = true;
    actualizarPantallaLCD();
    Serial.println(F("MSG_OK"));
  } else if (strcmp(comando, "ACK") == 0) {
    reconocerAlarmaActiva();
  } else if (strncmp(comando, "SET,", 4) == 0) {
    char* finTemperatura;
    long nuevaTemperatura = strtol(comando + 4, &finTemperatura, 10);
    if (finTemperatura == comando + 4 || *finTemperatura != ',') {
      Serial.println(F("ERR,FORMATO")); return;
    }
    char* inicioHumedad = finTemperatura + 1;
    char* finHumedad;
    long nuevaHumedad = strtol(inicioHumedad, &finHumedad, 10);
    if (finHumedad == inicioHumedad || *finHumedad != '\0' ||
        nuevaTemperatura < 0 || nuevaTemperatura > 60 || nuevaHumedad < 0 || nuevaHumedad > 100) {
      Serial.println(F("ERR,LIMITES")); return;
    }
    controladorAmbiental.establecerLimites((int)nuevaTemperatura, (int)nuevaHumedad);
    guardarLimitesEnEEPROM((int)nuevaTemperatura, (int)nuevaHumedad);
    if (numeroMedicion > 0) controladorAmbiental.actualizarEstadoAmbiental(ultimaMedicion);
    actualizarPantallaLCD();
    Serial.println(F("EVENT,CONFIG,LIMITES_GUARDADOS"));
    // La siguiente medición periódica confirma los límites a Processing.
  } else Serial.println(F("ERR,COMANDO_DESCONOCIDO"));
}

// Lee caracteres sin bloquear el loop; ejecuta una orden al recibir '\n'.
void recibirComandosPorSerial() {
  while (Serial.available() > 0) {
    char caracterRecibido = Serial.read();
    if (caracterRecibido == '\n') {
      if (!descartarComando && longitudComando > 0) {
        comandoRecibido[longitudComando] = '\0';
        ejecutarComandoRecibido(comandoRecibido);
      }
      longitudComando = 0;
      descartarComando = false;
    } else if (caracterRecibido != '\r' && !descartarComando) {
      if (longitudComando < sizeof(comandoRecibido) - 1) comandoRecibido[longitudComando++] = caracterRecibido;
      else { descartarComando = true; Serial.println(F("ERR,COMANDO_LARGO")); }
    }
  }
}

// Se ejecuta una vez al encender o reiniciar el Arduino.
void setup() {
  pinMode(PIN_LED_VERDE, OUTPUT);
  pinMode(PIN_LED_AMARILLO, OUTPUT);
  pinMode(PIN_LED_ROJO, OUTPUT);
  pinMode(PIN_PULSADOR, INPUT_PULLUP);
  Serial.begin(9600);
  sensorTemperaturaHumedad.begin();
  pantallaLCD.init();
  pantallaLCD.backlight();
  int temperaturaGuardada, humedadGuardada;
  cargarLimitesGuardados(temperaturaGuardada, humedadGuardada);
  controladorAmbiental.establecerLimites(temperaturaGuardada, humedadGuardada);
  actualizarPantallaLCD();
  Serial.println(F("READY,AMBIENT2"));
}

// Se repite constantemente; millis evita esperar con delay entre mediciones.
void loop() {
  recibirComandosPorSerial();
  revisarPulsador();
  if (millis() - tiempoUltimaMedicion >= INTERVALO_MEDICION) {
    tiempoUltimaMedicion = millis();
    leerSensorAmbiental();
  }
  actualizarLucesDeEstado();
}
