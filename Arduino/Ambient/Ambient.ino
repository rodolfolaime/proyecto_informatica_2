//Bibliotecas
#include <Wire.h>               //Permite la comunicacion I2C
#include <LiquidCrystal_I2C.h>  //Permite controlar la pantalla LCD
#include <DHT.h>                //Permite comunicarnos con el sensor y obtener temp y humedad
#include "Sensor.h"             //Biblioteca propia para manejar los sensores
#include "Control.h"            //Biblioteca propia para el control ambiental
#include <EEPROM.h>             //Incluyo para manejar la EEPROM
#include <stdlib.h>             //Biblioteca estandar para conversiones numericas

//Pines del circuito

const int PIN_DHT = 2;       //Sensor DHT22
const int LED_VERDE = 4;     // Estado normal
const int LED_AMARILLO = 5;  //Advertencia
const int LED_ROJO = 6;      //Alarma
const int PULSADOR = 7;      // Cambio de pantalla LCD

//********DATOS PARA EEPROM
//Estructura para guardar los limites configurados
struct Configuracion {
  float limiteT;  //4bytes
  float limiteH;
};
//Direccion inicial de almacenamiento
const int DIRECCION_EEPROM = 0;  //el 0 es la primera posicion de memoria

//*****************Comunicacion Serie********************
const long VELOCIDAD_SERIAL = 9600;

const int TAM_COMANDO = 40;
char comando[TAM_COMANDO];  //Arreglo de caracteres donde almacenamos  el comando recibido
int cantidad = 0;           // Cantidad de caracteres recibidos
bool comandoLargo = false;  // Permite descartar mensajes que superen la capacidad del arreglo

//******OBJETOS**********

//Pantalla LCD de 16x2 (16 columnas y 2 filas)
LiquidCrystal_I2C lcd(0x27, 16, 2);  // Objeto lcd con  direccion I2C 0x27
//Sensor de temperatura y humedad
DHT dht(PIN_DHT, DHT22);  // Pin 2 de entrada y DHT22 constante de la biblioteca que identifica el modelo del sensor

//Objetos para almacenar las mediciones
SensorTemperatura temperatura;  //clase SensorTemperatura y el objeto temperatura
SensorHumedad humedad;

//Objeto encargado del control ambiental
Control control;


//****CONTROL DE TIEMPO******
//Tiempo entre mediciones en milisegundos
unsigned long intervaloMedicion = 2000;  //Establece el tiempo entre mediciones, en milisegundos
unsigned long ultimaMedicion = 0;        //Guardara el momento en q realizamos la ultima lectura
//unsigned long tipo de dato entero sin signo que se utiliza para trabajar con millis()

//**********************Control del Pulsador***********************
int pantallaActual = 0;                //Pantalla seleccionada
int estadoAnterior = HIGH;             //Estado anterior del pulsador
const unsigned long ANTIRREBOTE = 50;  // Tiempo minimo entre pulsaciones aceptadas (50 milisegundos)
unsigned long ultimaPulsacion = 0;     //Guarda el momento de la utima pulsacion aceptada

// Configuracion inicial
void setup() {
  //Inicializacion de la comunicacion serie
  Serial.begin(VELOCIDAD_SERIAL);  //Serial es un objeto q proporciona Arduino y begin() metodo q inicia la comunicacion
  //Configuracion de las salidas
  pinMode(LED_VERDE, OUTPUT);
  pinMode(LED_AMARILLO, OUTPUT);
  pinMode(LED_ROJO, OUTPUT);

  //Configuracion del pulsador
  pinMode(PULSADOR, INPUT_PULLUP);  //Si el pulsador esta conectado a masa, al presionarlo leeremos LOW

  //Inicializacion de la pantalla LCD
  lcd.init();       // Inicializa la pantalla
  lcd.backlight();  // enciende su iluminacion

  //Inicializacion del sensor DHT22
  dht.begin();  //Prepara al sensor para realizar lecturas

  //Recuperar la configuracion al iniciar Arduino
  //Obtener datos de la EEPROM
  cargarConfiguracion();

  //Mostrar la pantalla de inicio
  actualizarPantalla();
}

// Programa Principal

void loop() {

  //Comprobar si se presiono el pulsador
  leerPulsador();
  //Comprobar si llego un comando desde Processing
  //recibirComando() devuelve true cuando se recibe un comando completo
  if (recibirComando()) {
    //Interpretar y ejecutar el comando recibido
    procesarComando();
  }

  //Comprobar si transcurrio el intervalo de medicion
  if (millis() - ultimaMedicion >= intervaloMedicion) {

    //Guardar el momento de la nueva medicion
    ultimaMedicion = millis();

    //Actualizar las mediciones utilizando el objeto DHT
    //Objeto=== metodos(objetoSensor)
    temperatura.actualizar(dht);
    humedad.actualizar(dht);
    //Recuperar las mediciones almacenadas
    float t = temperatura.leerMedicion();
    float h = humedad.leerMedicion();

    //Comprobar si las mediciones son validas
    if (medicionesValidas(t, h)) {
      //Mediciones correctas
      //Utilizar los metodos del objeto control
      //Evaluar las mediciones
      control.evaluar(t, h);

      //Obtener el estado del sistema
      Estado estado = control.obtenerEstado();

      //Encender el LED correspondiente
      actualizarSalidas(estado);

    } else {
      //Error en las mediciones

      //Informar el error del sensor
      control.indicarError();
      //Actualizar los LEDs segun el estado del sistema
      actualizarSalidas(control.obtenerEstado());
    }

    //Actualizar la informacion en la pantalla LCD 
    //Mostrar mensaje del nuevo estado
    actualizarPantalla();

    //Enviar los datos a Processing
    enviarDatos(t, h);
  }
}

//****Funciones Auxiliares*******


//Comprueba si las mediciones son validas
//Recibe: temperatura y humedad
//Devuelve: true si ambas meidiciones son validas
//Comprueba que no sean NaN y que respeten los rangos del sensor
bool medicionesValidas(float t, float h) {

  if (isnan(t) || isnan(h)) {
    return false;
  }
  //isnan() comprueba si un valor es NaN

  //Comprobar los rangos de las mediciones
  if (t < -40 || t > 80 || h < 0 || h > 100) {
    return false;
  }
  return true;
}
//////////////////////////////////////////////////////////////////////////
//Enciende el LED correspondiente al estado
//Recibe: estado actual del sistema
//No devuelve ningun valor
//Recibimos un parametro del tipo enumerado Estado
void actualizarSalidas(Estado estado) {

  //Apagar todos los LEDs
  digitalWrite(LED_VERDE, LOW);
  digitalWrite(LED_AMARILLO, LOW);
  digitalWrite(LED_ROJO, LOW);

  //Encender segun el estado recibido
  //Seleccionar las instrucciones segun el estado
  switch (estado) {

    case NORMAL:
      digitalWrite(LED_VERDE, HIGH);
      break;

    case ADVERTENCIA:
      digitalWrite(LED_AMARILLO, HIGH);
      break;

    case ALARMA:
      digitalWrite(LED_ROJO, HIGH);
      break;

    case ERROR_SENSOR:
      digitalWrite(LED_ROJO, HIGH);
      break;

    case INICIO:
      break;
  }
}
///////////////////////////////////////////////
//Muestra la temperatura y humedad en el LCD
//Recibe: temperatura en grados C y humedad en porcentaje
//No devuelve ningun valor

void mostrarMediciones(float t, float h) {
  lcd.clear();

  //Primera fila: temperatura

  lcd.setCursor(0, 0);
  lcd.print("Temp: ");
  lcd.print(t, 1);
  lcd.print(" C");

  //Segunda fila: humedad

  lcd.setCursor(0, 1);
  lcd.print("Hum: ");
  lcd.print(h, 1);
  lcd.print(" %");
}

///////////////////////////////////////////////////

//Actualizar la pantalla LCD segun el estado del sistema
//No recibe parametros ni devuelve valores
void actualizarPantalla() {

  Estado estado = control.obtenerEstado();
  if (estado == ERROR_SENSOR) {
    lcd.clear();
    lcd.setCursor(0, 0);
    lcd.print("ERROR SENSOR");
  } else if (estado == INICIO) {
    lcd.clear();
    lcd.setCursor(0, 0);
    lcd.print("Iniciando...");
  } else {

    switch (pantallaActual) {
      case 0:
        if (estado == ALARMA) {
          mostrarAlarmas();
        } else {
          mostrarMediciones(temperatura.leerMedicion(), humedad.leerMedicion());
        }
        break;

      case 1:
        mostrarRocio();

        break;

      case 2:
        mostrarLimites();

        break;
    }
  }
}
////////////////////////////////////////////////////////////////////////

//Decta una pulsacion y cambia de pantalla
//No recibe parametros ni devuelve valores

void leerPulsador() {

  //Leer el estado actual del pulsador
  int estadoActual = digitalRead(PULSADOR);

  //Detectar el cambiode HIGH a LOW
  if (estadoAnterior == HIGH && estadoActual == LOW) {
    //Evitar pulsaciones repetidas por rebote
    if (millis() - ultimaPulsacion >= ANTIRREBOTE) {

      ultimaPulsacion = millis();
      pantallaActual++;
      if (pantallaActual > 2) {
        pantallaActual = 0;
      }
      actualizarPantalla();
    }
  }
  //Guardar el estado para la siguiente lectura
  estadoAnterior = estadoActual;
}

/////////////////////////////////////////////////////////////
//Muestra los limites configurados en la LCD
void mostrarLimites() {
  lcd.clear();
  //Primera fila: Limite de temperatura
  lcd.setCursor(0, 0);
  lcd.print("Lim.Temp: ");
  lcd.print(control.obtenerLimiteTemperatura(), 1);

  //Segunda fila: limite de humedad
  lcd.setCursor(0, 1);
  lcd.print("Lim.Hum: ");
  lcd.print(control.obtenerLimiteHumedad(), 1);
}
////////////////////////////////////////////////////////////

//Muestra las causas de alarma en la  LCD
//No recibe parametros ni devuelve valores
void mostrarAlarmas() {

  lcd.clear();

  lcd.setCursor(0, 0);
  lcd.print("ALARMA: ");


  lcd.setCursor(0, 1);

  //Mostrar cada alarma activa
  if (control.obtenerAlarmaTemperatura()) {
    lcd.print("Temp ");
  }
  if (control.obtenerAlarmaHumedad()) {
    lcd.print("HUM ");
  }
  if (control.obtenerAlarmaCondensacion()) {
    lcd.print("COND ");
  }
}

//////////////////

//Muestra el punto de rocio y el riesgo de condensacion
void mostrarRocio() {

  lcd.clear();
  //Primera fila: punto de rocio
  lcd.setCursor(0, 0);
  lcd.print("Rocio: ");
  lcd.print(control.obtenerPuntoRocio(), 1);
  lcd.print(" C");

  //Segunda fila: riesgo de condensacion
  lcd.setCursor(0, 1);

  if (isnan(control.obtenerSuperficie()) || isnan(control.obtenerPuntoRocio())) {
    lcd.print("Sin evaluar");
  } else if (control.obtenerAlarmaCondensacion()) {
    lcd.print("Riesgo: SI");
  } else {
    lcd.print("Riesgo: NO");
  }
}
//////////////////////////////////////////

//Guardar los limites actuales en EEPROM
//No recibe parametros ni devuelve valores
void guardarConfiguracion() {
  //Crear una variable de tipo estructura
  Configuracion datos;

  //Obtener los limites actuales
  datos.limiteT = control.obtenerLimiteTemperatura();
  datos.limiteH = control.obtenerLimiteHumedad();

  //Guardar la estructura en EEPROM
  EEPROM.put(DIRECCION_EEPROM, datos);  //METODO: Guarda la estructura completa en la memoria
}
//////////////////////////////////////////////
//Recupera los limites guardados en EEPROM
//No recibe parametros ni devuelve valores
void cargarConfiguracion() {
  //Variable para recibir los datos guardados
  Configuracion datos;

  //Leer los datos en la memoria EEPROM
  EEPROM.get(DIRECCION_EEPROM, datos);  //obtiene los datos de la memoria EEPROM

  //Validar y actualizar los limites
  control.establecerLimites(datos.limiteT, datos.limiteH);
}

///////////////////////////////////////////////
//Envia las mediciones y el estado por puerto serie
//Recibe: temperatura y humedad medidas
void enviarDatos(float t, float h) {
  Serial.print(t, 1);
  Serial.print(",");

  Serial.print(h, 1);
  Serial.print(",");

  Serial.print(control.obtenerPuntoRocio(), 1);
  Serial.print(",");

  Serial.print(control.obtenerEstado());
  Serial.print(",");

  Serial.print(control.obtenerAlarmaTemperatura());
  Serial.print(",");

  Serial.print(control.obtenerAlarmaHumedad());
  Serial.print(",");

  Serial.print(control.obtenerAlarmaCondensacion());
  Serial.print(",");

  //Enviar los limites configurados
  Serial.print(control.obtenerLimiteTemperatura(), 1);
  Serial.print(",");
  Serial.print(control.obtenerLimiteHumedad(), 1);
  Serial.print(",");

  //Enviar la temperatura de superficie

  Serial.print(control.obtenerSuperficie(), 1);
  Serial.print(',');

  //Enviar el intervalo de medicion actual
  Serial.println(intervaloMedicion);  //Envia el intervalo y finaliza la linea
}
///////////////////////////////////////////
//Recibe caracteres por puerto serie
//Devuelve true cuando recibe un comando completo
bool recibirComando() {

  //Seraial.avvailable devuelve cuantos bytes tenemos disponibles para leer
  //Mientras existan caracteres disponibles
  while (Serial.available() > 0) {
    char c = Serial.read();  //Lee el siguiente byte recibido

    //Ignorar el retorno de carro
    // Retorno de carro q ignoramos
    if (c == '\r') {
      continue;  //Pasa a la sig iteracion del ciclo
    }
    //Detectar el final del mensaje()

    if (c == '\n') {
      //Indica el final de una cadena de caracteres
      comando[cantidad] = '\0';
      //Comprobar que el mensaje no sea largo ni vacio
      bool valido = !comandoLargo && cantidad > 0;

      //Preparar la recepcion del siguiente mensaje
      cantidad = 0;
      comandoLargo = false;
      return valido;
    }
    //Almacenar el caracter recibido
    //Guardar caracteres sin superar el arreglo
    if (cantidad < TAM_COMANDO - 1) {
      comando[cantidad] = c;
      cantidad++;

    } else {
      comandoLargo = true;
    }
  }
  //Todavvia no se recibio un msj completo y aceptable

  return false;
}
//////////////////////////////////////////////
//Interpreta el comando recibido desde el Processing
void procesarComando() {

  //Comprobar el formato incial del mensaje
  //Comprueba si falta la primera coma
  if (comando[1] != ',') {
    return;  //Termina la funcion sin devolver ningun valor
  }
  //Identifica una solicitud para cambiar los limites
  if (comando[0] == 'L') {
    // Modificar los limites
    char *inicio = &comando[2];  //puntero q apunta a la direccion de la temperatura primer valor

    char *fin;
    float nuevoT = strtod(inicio, &fin);  // inicio:indica desde donde debe comenzar a leer &fin permite q la funcion modifique nuestro puntero fin para indicarnos donde termino de leer

    //Comprobar q se leyo un numero de temperatura seguido de una coma
    //*fin !=',' significa q el caracter donde termino de leer no es una coma
    if (fin == inicio || *fin != ',') {
      return;
    }
    //Avanzar al comienzo del segundo numero
    inicio = fin + 1;
    //Convertir el limite de humedad
    float nuevoH = strtod(inicio, &fin);

    //Comprobar que el segundo numero sea correcto
    if (fin == inicio || *fin != '\0') {
      return;
    }

    //Actualizar y guardar los limites sin son validos
    if (control.establecerLimites(nuevoT, nuevoH)) {
      guardarConfiguracion();
      //Si devuelve true se guardan los limites aceptados en la EEPROM
    }

  } else if (comando[0] == 'S') {  // Identifica una solicitud para cambiar la superficie
    //Modificar la temperatura de superficie
    //Convertir la temperatura de superficie
    char *inicio = &comando[2];
    char *fin;

    float superficie = strtod(inicio, &fin);

    //Validar la conversion
    if (fin == inicio || *fin != '\0') {
      return;
    }
    //Validar el rango permitido
    if (isnan(superficie) || superficie < -40 || superficie > 80) {
      return;
    }
    //Actualizar la temperatura de superficie
    control.establecerSuperficie(superficie);

  } else if (comando[0] == 'I') {

    //Convertir el invertalo recibido
    char *inicio = &comando[2];
    char *fin;

    float nuevo = strtod(inicio, &fin);

    //Validar la conversion y el rango permitido
    if (fin == inicio || *fin != '\0' || isnan(nuevo) || nuevo < 2000 || nuevo > 60000) {
      return;
    }
    //Convertir a entero sin signo
    unsigned long ms = (unsigned long)nuevo;
    //Permitir solamente segundos enteros
    if (nuevo != ms || ms % 1000 != 0) {
      return;
    }
    //Actualizar el intervalo de medicion
    intervaloMedicion = ms;
  }
}
