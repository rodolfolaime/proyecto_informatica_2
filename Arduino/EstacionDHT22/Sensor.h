#ifndef SENSOR_H
#define SENSOR_H

#include <DHT.h>

// Clase base: contiene el valor comun a cualquier medicion.
class Sensor {
protected:
  float valor;
public:
  Sensor();
  float leerMedicion();
};

// Hereda el valor y el metodo de lectura de Sensor.
class SensorTemperatura : public Sensor {
public:
  void actualizar(DHT &dispositivo);
};

// Hereda el valor y el metodo de lectura de Sensor.
class SensorHumedad : public Sensor {
public:
  void actualizar(DHT &dispositivo);
};

#endif
