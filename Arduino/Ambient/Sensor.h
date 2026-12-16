#ifndef SENSOR_H
#define SENSOR_H
#include <DHT.h>

//****Clase BASE del SENSOR*****

class Sensor {

protected:
  //Permite que la clase y subclases accedan al atributo

  float valor;  // Atributo que almacena una medicion

public:
  //Permite acceder a los metodos desde fuera de la clase

  Sensor();              // DECLARACION del Constructor es un metodo especial
  float leerMedicion();  // Metodo que devuelve la medicion
};
//Clase hija para temperatura
//: public Sensor indica que estamos heredando de la clase Sensor
class SensorTemperatura : public Sensor {
public:
  void actualizar(DHT &dht);  //DHT tipo de objeto que recibe un metodo
                              //& paso por referencia permite utilizar el objeto original sin crear copia
                              //dht nombre del parametro recibido
                              //void el metodo no devuelve ningun valor
};

//Clase hija para humedad
class SensorHumedad : public Sensor {
public:
  void actualizar(DHT &dht);
};

#endif

// guardas de inclusion