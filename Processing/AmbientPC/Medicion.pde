//Clase que almacena los datos recibidos de Arduino
class Medicion {

//Mediciones ambientales
float temperatura;
float humedad;
float puntoRocio;

//Estado del sistema
int estado;

//Causas de alarma
boolean alarmaTemperatura;
boolean alarmaHumedad;
boolean alarmaCondensacion;

//Parametros de configuracion 
float limiteT;
float limiteH;
float superficie;

//Intervalo de medicion en milisegundos
int intervalo; //32 bits

//Momento en que se recibio la medicion
long instante; 

//Actualizar los atributos con los datos recibidos

void actualizar(String[] datos){
  
temperatura = float(datos[0]);
humedad = float(datos[1]);
puntoRocio = float(datos[2]);

estado = int(datos[3]);

alarmaTemperatura = int(datos[4]) == 1;
alarmaHumedad = int(datos[5]) == 1;
alarmaCondensacion = int(datos[6]) == 1;

limiteT = float(datos[7]); 
limiteH = float(datos[8]);
superficie = float(datos[9]);

//Obtener el intervalo de medicion
intervalo = int(datos[10]);

}




}
