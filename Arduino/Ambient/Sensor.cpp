//Implentaciones de la clase Sensor
#include "Sensor.h"
//Constructor: inicializa el atributo valor
Sensor::Sensor() {
  valor = 0;  //es un valor inicial no una medicion real
}
// Devuelve la ultima medicion almacenada
// Permite consultar el numero guardado en el atributo valor
float Sensor::leerMedicion() {
  return valor;
}

//Lee y almacena la temperatura del DHT22
void SensorTemperatura::actualizar(DHT &dht) {
  valor = dht.readTemperature();
}
//Lee y almacena la humedad del DHT22
void SensorHumedad::actualizar(DHT &dht) {
  valor = dht.readHumidity();
}