#include "Sensor.h"

// Constructor: inicializa el valor de cada objeto Sensor.
Sensor::Sensor() {
  valor = 0;
}

// Devuelve la ultima medicion guardada en el objeto.
float Sensor::leerMedicion() {
  return valor;
}

// Obtiene la temperatura del DHT22 y guarda el valor heredado.
void SensorTemperatura::actualizar(DHT &dispositivo) {
  valor = dispositivo.readTemperature();
}

// Obtiene la humedad del mismo DHT22 y guarda su propio valor.
void SensorHumedad::actualizar(DHT &dispositivo) {
  valor = dispositivo.readHumidity();
}
