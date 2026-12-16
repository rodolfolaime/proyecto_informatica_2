#ifndef CONTROL_H
#define CONTROL_H
//************Configuracion de advertencia*************
const float FACTOR_ADVERTENCIA = 0.90;

//*******************Calculo Numerico del Punto de Rocio*************

const float A = 17.62;           //Constante de Magnus
const float B = 243.12;          //Constante de Magnus
const float TOLERANCIA = 0.001;  //Tolerancia de convergencia
const int MAX_ITERACIONES = 30;  //Maximo de iteraciones

//********ESTADOS DEL SISTEMA*********************

// Es un tipo de dato que nos permite representar valores mediante nombres
//Ej INICIO= 0, NORMAL=1, ADVERTENCIA=2 ...
// Definimos  un nuevo tipo de dato(enum) llamado ESTADO
enum Estado {
  INICIO,
  NORMAL,
  ADVERTENCIA,
  ALARMA,
  ERROR_SENSOR
};

//**************Clase de Control Ambiental*****************

class Control {

private:
  float limiteTemperatura;  //Temperatura maxima permitida
  float limiteHumedad;      //Humedad maxima permitida
  Estado estadoActual;      //Estado del sistema

  bool alarmaTemperatura;  //Indica si supera el limite de temperatura
  bool alarmaHumedad;      //Indica si supera el limite de humedad

  float puntoRocio;  //Punto de rocio calculado en grados C

  float temperaturaSuperficie;  // Temperatura ingresada por el usuario almacena la temp de superficie que queremos supervisar
  bool alarmaCondensacion;      //Indica si existe riesgo de condensacion Guarda true si existe riesgo de condensacion o false si no se detecto


public:
  Control();  //Constructor

  //Evalua las mediciones y actualiza el estado
  void evaluar(float t, float h);
  //Recibe 2 parametros porque necesita conocer la temperatura t y la humdad h para compararla con los limites
  //Devuelve el estado actual del sistema

  Estado obtenerEstado();  // Devuelve el estado actual del sistema

  //Establece el estado de error del sensor
  void indicarError();

  //Metodos para consultar los limites
  float obtenerLimiteTemperatura();
  float obtenerLimiteHumedad();

  //Calcula el punto de rocio mediante Newton-Raphson
  float calcularRocio(float t, float h);

  //Devuelve el punto de rocio calculado
  float obtenerPuntoRocio();

  //Permite modificar la temperatura de superficie
  void establecerSuperficie(float superficie);

  //Consultar las causas de alarma
  //Cada metodo devolvera un true o falsee

  bool obtenerAlarmaTemperatura();
  bool obtenerAlarmaHumedad();
  bool obtenerAlarmaCondensacion();

  //Devuelve la temperatura de superficie ingresada
  float obtenerSuperficie();

  //Modifica los limites ambientales y nos da un true o false si los limites fueron aceptados o rechazados
  bool establecerLimites(float nuevoT, float nuevoH);
};
#endif