//Prepara los datos para guardar Archivos.pde

//Rutas de los archivos de almacenamiento
String rutaMediciones;
String rutaEventos; 

//Objeto encargado de manejar los archivos CSV
ArchivoCSV archivoCSV = new ArchivoCSV();

//Obtener la fecha y hora local

String obtenerFechaHora(){

return year() + "-" +nf(month(),2) + "-" + nf(day(),2) + 
" " + nf(hour(),2) + ":" + nf(minute(),2) +
":" + nf(second(),2);
//nf() para q los numeros tengan como minimo dos digitos

}
//Guardar una medicion en el archivo CSV
void guardarMedicion(Medicion m){

//Nombres de las columnas
String encabezado = "Instante,FechaHora,Temperatura,Humedad,"+
                    "PuntoRocio,Estado,AlarmaT,AlarmaH,"+
                    "AlarmaC,LimiteT,LimiteH,Superficie,Intervalo";
                    
//Preparar la informacion de la medicion
String linea = m.instante + "," +
               obtenerFechaHora() + "," +
               m.temperatura + "," +
               m.humedad + "," +
               m.puntoRocio + "," +
               m.estado + "," + 
               int(m.alarmaTemperatura) + "," +
               int(m.alarmaHumedad) + "," +
               int(m.alarmaCondensacion) + "," +
               m.limiteT +"," +
               m.limiteH +"," +
               m.superficie + "," +
               m.intervalo;
               
 //Agregar la medicion al archivo
 archivoCSV.agregar(rutaMediciones,encabezado,linea);
 //rutaMediciones donde guardar
 //encabezado los nombres de las columnas
 //linea inforamacion que queremos guardar
 //nuestra clase se encargara de abrir el archivo, escribir y cerrarlo
}

//Guardar un acontecimiento importante(eventos)
void guardarEvento(Medicion m, String evento){

String encabezado = "Instante,FechaHora,Evento,Temperatura,Humedad,"+
                    "PuntoRocio,Estado,AlarmaT,AlarmaH,"+
                    "AlarmaC,LimiteT,LimiteH,Superficie,Intervalo";
                    
//Preparar la informacion de la medicion
String linea = m.instante + "," +
               obtenerFechaHora() + "," +
               evento + "," +
               m.temperatura + "," +
               m.humedad + "," +
               m.puntoRocio + "," +
               m.estado + "," + 
               int(m.alarmaTemperatura) + "," +
               int(m.alarmaHumedad) + "," +
               int(m.alarmaCondensacion) + "," +
               m.limiteT +"," +
               m.limiteH +"," +
               m.superficie + "," +
               m.intervalo;

 archivoCSV.agregar(rutaEventos,encabezado,linea);

}
//Detectar acontecimientos importantes
void registrarEventos(Medicion anterior, Medicion nueva){

//Registrar la primera medicion recibida
if(!configuracionCargada){
guardarEvento(nueva,"INICIO");
return;}

//Detectar cambios de estado o causas de alarma
if(anterior.estado != nueva.estado ||
  anterior.alarmaTemperatura != nueva.alarmaTemperatura ||
  anterior.alarmaHumedad != nueva.alarmaHumedad ||
  anterior.alarmaCondensacion != nueva.alarmaCondensacion){
    
    guardarEvento(nueva,"CAMBIO_ESTADO_ALARMA");
}
 //Detectar cambios en la temperatura de superficie
 boolean cambioSuperficie =
   anterior.superficie != nueva.superficie &&
   !(Float.isNaN(anterior.superficie) &&
   Float.isNaN(nueva.superficie));

//Detectar cambios de configuracion

if(anterior.limiteT != nueva.limiteT ||
  anterior.limiteH != nueva.limiteH ||
  cambioSuperficie ||
  anterior.intervalo != nueva.intervalo){
    
    guardarEvento(nueva,"CAMBIO_CONFIGURACION");
}
}
//Recuperar las mediciones almacenadas
void recuperarMediciones(){
//Comprobar si existe el archivo
File archivo = new File(rutaMediciones);

if(!archivo.exists()){
return;
}

//Leer las lineas del archivo
String [] lineas = loadStrings(rutaMediciones); //LoadStrings es una funcion que lee un archivo de texto y devuelve un arreglo de cadenas

if(lineas == null || lineas.length <= 1){
return;
}

//Determinar desde donde recuperar las mediciones
int inicio = max(1, lineas.length - historial.MAX_MEDICIONES);

//Recorrer las mediciones guardadas

for(int i= inicio; i <lineas.length; i++){
//Separar las columnas del CS
String [] datos = split(lineas[i],',');
//Comprobar la cantidad de columnas
if(datos.length == 13){
  //Crear un objeto para la medicion recuperada
  Medicion recuperada = new Medicion();
  
  //Recupear el instante original
  recuperada.instante = Long.parseLong(datos[0]);
  //convierte una cadena de caracteres en un numero entero de tipo long
  
  //Obtener los datos ambientales obtener una parte de un arreglo
  String [] valores = subset(datos,2);
  //Cargar los atributos de la medicion
  recuperada.actualizar(valores);
  //Agregar la medicion a la lista 
  //agregamos el objeto reconstruido a nuestra lista simplemente enelazada
  historial.agregar(recuperada);
  
  
}
}

}
