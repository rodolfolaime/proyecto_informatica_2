#include "Control.h"
#include <math.h>  //Biblioteca de funciones matematicas
//Constructor: establece los limites y el estado incial

Control::Control() {

  limiteTemperatura = 30.0;
  limiteHumedad = 75.0;
  estadoActual = INICIO;

  //Inicialmente no hay alarmas detectadas

  alarmaTemperatura = false;
  alarmaHumedad = false;

  puntoRocio = NAN;  //Todavia no se realizo el calculo

  temperaturaSuperficie = NAN;  //Temperatura todavia desconocida
  alarmaCondensacion = false;   // Sin alarma detectada incialmente
}

//Recibe la temperatura y la humedad medidas
//Actualiza el estado segun los limites configurados

void Control ::evaluar(float t, float h) {
  //Calcular y almacenar el punto de Rocio
  puntoRocio = calcularRocio(t, h);

  //Evaluar el riesgo de condensacion
  alarmaCondensacion = false;

  if (!isnan(temperaturaSuperficie) && !isnan(puntoRocio)) {
    alarmaCondensacion = (temperaturaSuperficie <= puntoRocio);
  }



  //Comprobar cada limite por seperado
  alarmaTemperatura = (t > limiteTemperatura);
  alarmaHumedad = (h > limiteHumedad);

  //Determinar el estado del sistema

  if (alarmaTemperatura || alarmaHumedad || alarmaCondensacion) {
    estadoActual = ALARMA;

  } else if (t >= limiteTemperatura * FACTOR_ADVERTENCIA || h >= limiteHumedad * FACTOR_ADVERTENCIA) {

    estadoActual = ADVERTENCIA;
  } else {

    estadoActual = NORMAL;
  }
}

//Permite consultar el estado del sistema desde el exterior
Estado Control::obtenerEstado() {

  return estadoActual;
}
//Cambia el estado cuando falla una medicion
void Control::indicarError() {
  estadoActual = ERROR_SENSOR;

  //Descartar las alarmas de la medicion anterior
  alarmaTemperatura = false;
  alarmaHumedad = false;
  puntoRocio = NAN;  // Esto evita  conservar un punto de rocio anterior como si fuera una medicion actual cuando falla el sensor

  alarmaCondensacion = false;  //Si falla el sensor, no podemoms determinar el riesgo de condensacion
}

//Devuelve el limite de temperatura
float Control::obtenerLimiteTemperatura() {
  return limiteTemperatura;
}

// Devuelve el limite de humedad
float Control::obtenerLimiteHumedad() {
  return limiteHumedad;
}

//Recibe: temperatura ambiente y humedad relativa
//Devuelve: punto de rocio o NAN si falla el calculo
float Control::calcularRocio(float t, float h) {

  //Validar la humedad para calcular el logaritmo
  if (h <= 0 || h > 100) {
    return NAN;
  }
  //Ecuacion de Magnus
  float gamma = log(h / 100.0) + (A * t) / (B + t);

  //Aproximacion incial
  float x = t;

  //Metodo de Newton-Raphson
  for (int i = 0; i < MAX_ITERACIONES; i++) {

    float f = (A * x) / (B + x) - gamma;

    float derivada = (A * B) / ((B + x) * (B + x));

    float nuevo = x - f / derivada;

    //Comprobar si llegamos al resultado
    //fabs valor absoluto
    if (fabs(nuevo - x) < TOLERANCIA) {
      return nuevo;
    }
    x = nuevo;
  }
  //No se encontro una solucion
  return NAN;
}

//Permite consultar el punt de rocio almacenado
float Control::obtenerPuntoRocio() {
  return puntoRocio;
}

//Recibe y almacena la temperatura de superficie
//No devuelve ningun valor
void Control::establecerSuperficie(float superficie) {
  temperaturaSuperficie = superficie;
}
//Devuelve si existe alarma de temperatura
bool Control::obtenerAlarmaTemperatura() {
  return alarmaTemperatura;
}

//Devuelve si existe alarma de Humedad
bool Control::obtenerAlarmaHumedad() {
  return alarmaHumedad;
}

//Devuelve si existe alarma de condensacion
bool Control::obtenerAlarmaCondensacion() {
  return alarmaCondensacion;
}

//////////////////////////////////////////////////
//Permite consultar la temperatura de superficie
float Control::obtenerSuperficie() {
  return temperaturaSuperficie;
}

/////////////////////////////////////////////////////
//Recibe: nuevos limites de temperatura y humedad
//Devuelve: true si los limites fueron aceptados
bool Control::establecerLimites(float nuevoT, float nuevoH) {

  //Validar los nuevos limites
  if (isnan(nuevoT) || isnan(nuevoH)) {
    return false;
  }
  if (nuevoT < 1 || nuevoT > 80 || nuevoH < 1 || nuevoH > 100) {
    return false;
  }

  //Actualizar los atributos
  limiteTemperatura = nuevoT;
  limiteHumedad = nuevoH;

  return true;
}
