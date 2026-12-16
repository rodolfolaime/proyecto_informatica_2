
//Se encarga de escribir los archivos
package ambientcsv;

import java.io.File; // Clase File: Representar un archivo  y consultar sus caracteristicas
import java.io.FileWriter; //Clase FileWriter: escribir informacion en un archivo 
import java.io.IOException;//Clase IOException representar errores de entrada y salida de datos

public class ArchivoCSV{

//Agregar una linea al archivo CSV

public void agregar(String ruta, String encabezado, String linea){
 try{
 File archivo = new File(ruta); //Creacion del objeto archivo inicializa con una direccion ruta
 
 boolean vacio = archivo.length() == 0; //comprueba que el archivo creado true:si esta vacio, false=  si no esta vacio
 
 FileWriter escritor = new FileWriter(archivo,true);// true: activa el modo de escritura por agregado al final, conocido como append
 
 //si fuera false sobrecribe el archivo

if(vacio){
escritor.write(encabezado + "\n"); //Escribe un encabezado si el archivo esta vacio
}
escritor.write(linea + "\n"); //escribe la informacion y hace un salto de linea

escritor.close(); // cerramos el archivo para finalizar la escritura

 }catch(IOException e){
   
 System.err.println("Error al escribir: " + ruta);
 }
//
//try{//Intentar escribir el archivo}catch(IOException e){//Actuar si ocurre un error de escritura}


}












}
