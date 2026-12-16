//Configuracion inicial

//Libreria para la comunicacion serie
import processing.serial.*; //Nos permite enviar y recibir informacion mediante el puerto serie
import ambientcsv.ArchivoCSV;// importamos libreria propia
import java.io.File;

//Objeto para la comunicacion serie
Serial puerto;
//Velocidad de comunicacion
final int VELOCIDAD_SERIAL =9600; //final indica q la variable cuyo valor no podra modificarse

//Objeto que almacena la medicion actual
Medicion actual = new Medicion();

//Lista que almacena el historial para la grafica
ListaMediciones historial = new ListaMediciones();

//Estados de la comunicacion
final int ESPERANDO = 0; //Identifica 
final int CONECTADO = 1;
final int SIN_DATOS = 2;

//Estado incial del Processing
int estadoPC = ESPERANDO;

//Momento de la ultima recepcion

int ultimaRecepcion = 0;

//Parametros modificables desde Processing
float limiteTConfig;
float limiteHConfig;
float superficieConfig;
int intervaloConfig; //Valor seleccionado mendiante los botones, en segundos

//Intervalo enviado pendiente de confirmacion
int intervaloSolicitado = 0; //valor enviado a Arduino, en milisegundos
//Indicar si recibimos la configuracion inicial
boolean configuracionCargada = false;
void setup(){
size(1000,650);// Establece el ancho y alto de la ventana en pixeles

//Establecer las rutas de los archivos CSV
rutaMediciones = sketchPath("mediciones.csv"); // permite obtener una ruta dentro de la carpeta del proyecto
rutaEventos = sketchPath("eventos.csv");

//REcuperar el historial anterior
recuperarMediciones();

//Mostrar los puertos serie disponibles
printArray(Serial.list()); //Serial.list() Devuelve un arreglo con los puertos disponiles
//printArray() muestra los elementos de ese arreglo en la consolsa

//Establecer la comunicacion con Arduino
puerto = new Serial(this,"COM5",VELOCIDAD_SERIAL);


}

//Ejecucion continua
void draw(){
  //Recibir y almacenar las mediciones
  recibirDatos();
  
  //Evaluar el estado de la comunicacion
  evaluarComunicacion();
  
  background(240);//Pinta el fondo de gris claro
  //Dibyjar el encabezado
  dibujarEncabezado();
  //Mostrar las mediciones actuales
  dibujarMediciones();
  
  //Mostrar el estado y las alarmas
  dibujarEstado();
  //Mostrar los controles de configuracion
  dibujarConfiguracion();
  //Dibujar la grafica ambiental
  dibujarGrafico();

}

////////////////////////////////////////////////////////////////////////

//Funcion para recibir los datos de Arduino


void recibirDatos(){
  //Comprobar que existe el objeto de comunicacion
  if(puerto == null){
    return;
  }
  //Comprobar si hay datos disponibles
  //Devuelve la cantidad de bytes disponibles para leer
  if(puerto.available()==0){
    return;
  }
  
//Leer hasta encontrar el salto de linea
String linea = puerto.readStringUntil('\n');
//Comprobar que se recibieron datos
if(linea==null){
  return;
}
//Eliminar espacios y saltos de linea
linea = trim(linea);
//Separar los datos utilizando la coma
String[] datos = split(linea,',');

//Comprobar que llegaron los once datos
if(datos.length != 11){
return;

}
//Crear un objeto para la nueva medicion
 Medicion nueva = new Medicion(); //Crea un objeto independiente
 
//Almacenar los datos recibidos
nueva.actualizar(datos); //Almacena los once datos recibidos
//Registrar el instante de recepcion
nueva.instante = System.currentTimeMillis();//System clase propia de Java metodo que obtiene el tiempo actual en milisegundos,
//nueva.instante: atributo donde almacenamos ese valor

//Detectar acontecimientos importantes
registrarEventos(actual, nueva);

//Actualizar la medicion actual
actual = nueva; //Hace que actual se refiera a la ultima medicion

//Comprobar si Arduino acepto el intervalo
if(actual.intervalo == intervaloSolicitado){
  intervaloSolicitado = 0;
}


//Obtener la configuracion inicial de Arduino
if(!configuracionCargada){
limiteTConfig = actual.limiteT;
limiteHConfig = actual.limiteH;
superficieConfig = actual.superficie;
intervaloConfig = actual.intervalo/1000;

configuracionCargada = true;
}




//Incorporar la medicion al historial
historial.agregar(nueva); //Agrega la medicion al final de la lista enlazada 

//Guardar la medicion en el archivo CSV
guardarMedicion(nueva);

//Registrar el momento de recepcion
ultimaRecepcion = millis();

//Indicar que estamos recibiendo datos
estadoPC = CONECTADO;



}
///////////////////////////////////////////////////
//Comprobar el estado de la comunicacion
void evaluarComunicacion(){

//Evaluar si dejamos de recibir mediciones
if(estadoPC == CONECTADO){
  
//Utilizar el mayor de los dos intervalos
int espera =max(actual.intervalo,intervaloSolicitado)*3;

if(millis()-ultimaRecepcion > espera){
  
estadoPC=SIN_DATOS;

}
}
}
////////////////////////////////////////////////////////////
//Enviar la configuracion seleccionada a Arduino
void enviarConfiguracion(){
//Enviar los limites de temperatura y humedad
puerto.write("L," + limiteTConfig + "," + limiteHConfig + "\n");
//Enviar la superficie si esta definida
if(!Float.isNaN(superficieConfig)){
puerto.write("S," + superficieConfig + "\n");//true si contiene un valor false si no contiene y no envia
}
//Recordar el intervalo solicitado
intervaloSolicitado = intervaloConfig * 1000;
//Enviar el nuevo intervalo 
puerto.write("I," + intervaloSolicitado + "\n");

}
