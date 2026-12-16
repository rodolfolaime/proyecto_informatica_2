//Nodo de la lista simplemente enlazada

class Nodo {

Medicion dato;

Nodo siguiente; //objeto

//Constructor del nodo 
Nodo(Medicion dato){
this.dato = dato;
siguiente = null;

}
}

//Clase que administra la lista simplemente enlazada
class ListaMediciones{

  //Referencias al primer y ultimo nodo
  
  Nodo primero;
  Nodo ultimo;
  
  // Cantidad de nodos almacenados
  
  int cantidad;
  //Cantidad maxima de mediciones en la grafica (memoria RAM)
  final int MAX_MEDICIONES = 60; // final indica q el valor de esta variable no se podra modificar
  
//Constructor de la lista
ListaMediciones(){
primero = null; //Permite acceder al comienzo de la lista y recorrerla
ultimo = null; // Permite agregar un nodo al final sin recorrer toda la lista
cantidad = 0;// Permite saber cuantas mediciones tenemos almacenadas

}
//Agregar una medicion al final de la lista
void agregar(Medicion m){
  //Crear un nuevo nodo
  Nodo nuevo = new Nodo(m);
  //Comprobar si la lista esta vacia
  if(primero == null){
    primero = nuevo;
    ultimo = nuevo;
  }else {
    //Enlazar el nuevo nodo al ultimo
    ultimo.siguiente = nuevo;
    //Actualizar la referencia al ultimo nodo
    ultimo = nuevo;
  }
  cantidad ++;
  // Eliminar la medicion mas antigua si se supera el maximo
  //FIFO Primero en entrar, primero en salir
  if(cantidad > MAX_MEDICIONES){
  primero = primero.siguiente;  //Elimina el primer nodo de la lista al desplazar la referencia al siguiente
  cantidad --; // vuelve de 61 a 60
  }
}



}
