//Dibujar la grafica del historial ambiental
void dibujarGrafico(){
//Posicion y dimensiones de la grafica
int x = 70;
int y = 410;
int ancho = 860;
int alto = 180;
//Dibujar el fondo de la grafica
stroke(100);
fill(255);
rect(x,y,ancho,alto);

//Dibujar las divisiones horizontales
for(int i = 0; i <= 5 ;i++){
  float posicionY = y + alto - i * alto/5;
  
  //Dibujar la linea horizontal
  stroke(210);
  line(x,posicionY, x + ancho, posicionY);
  
  //Mostrar la escala de temperatura
  fill(40);
  textSize(12);
  textAlign(RIGHT,CENTER);
  text(-40 + i * 24 , x - 10 , posicionY);
  
  //Mostrar la escala de humedad
  textAlign(LEFT,CENTER);
  text(i * 20, x + ancho +10,posicionY); 
}
textAlign(LEFT,BASELINE);
//Indicar las unidades de cada escala
fill(40);
textSize(12);
text("C",x - 25, y -10);
text("%", x + ancho + 10, y - 10);
//Dibujar las tres variables ambientales
dibujarCurva(0,color(220,50,50),x,y,ancho,alto,-40,80);
dibujarCurva(1,color(50,100,220),x,y,ancho,alto,0,100);
dibujarCurva(2,color(0,150,80),x,y,ancho,alto,-40,80);
//Referencias de las curvas
textSize(14);
fill(220,50,50);
text("Temperatura",200,390);
fill(50,100,220);
text("Humedad",450,390);
fill(0,150,80);
text("Punto de rocio",650,390);
// Dibujar la escala horizontal de tiempo
//Compruebo que exista al menos una medcion antes de acceder a los nodos
if(historial.primero != null){
  //Diferencia de tiempo entre la ultima y la primera medicion expresada en miliseg
long duracion = historial.ultimo.dato.instante - historial.primero.dato.instante;

fill(40);
textSize(12);
textAlign(CENTER,CENTER);

 for(int i=0; i<= 5 ; i++){
   
   //Dividimos horizontalmente la grafica en cinco partes iguales
   float posicionX = x + i * ancho/5.0;
   
   //Conversion de mili a seg y calculo de cada valor de division
   float segundos = duracion/1000.0 * i/5.0;
   //nf() permite controlar el formato con el que mostramos un numero se muestra un decimal "23.5"
   text(nf(segundos,0,1), posicionX, y + alto + 15);
 }
 text("Tiempo transcurrido (s)", x + ancho/2, y + alto + 35);
 textAlign(LEFT,BASELINE);
}
}

///////////////////////
//Dibujar una curva utilizando la lista de mediciones
void dibujarCurva(int tipo, int colorCurva, int x, int y, int ancho, int alto, float minimo, float maximo){
// Comprobar que existan mediciones
if(historial.primero == null){
return;
}

//Obtener el instante inicial y la duracion
long inicio = historial.primero.dato.instante;
long duracion = historial.ultimo.dato.instante - inicio;

if(duracion <=0 ){
duracion = 1;}

//Comenzar desde el primer nodo
Nodo nodo = historial.primero;

//Coordenadas de la medicion anterior
float anteriorX = 0;
float anteriorY = 0;

//Indicar si existe un punto anterior valido
boolean anteriorValido = false;


//Recorrer todos los nodos de la lista
while(nodo != null){
//Seleccionar la variable que se desea graficar
float valor = 0;
if(tipo == 0){
valor = nodo.dato.temperatura;
}else if(tipo == 1){
  valor = nodo.dato.humedad;
}else if(tipo == 2){
  valor = nodo.dato.puntoRocio;
}
//Comprobar que la medicion se valida
if(!Float.isNaN(valor) && valor >= minimo && valor <= maximo){
  //Calcular el tiempo transcurrido
  float tiempo = (float)(nodo.dato.instante - inicio);
  
  //Convertir los datos en coordenadas
  //Posicion en x e y
  float px = map(tiempo,0,(float)duracion,x,x + ancho);
  float py = map(valor, minimo,maximo, y + alto,y);
  
  //Seleccionar el color de la curva
  stroke(colorCurva);
  
  //Dibujar la linea entre mediciones
  if(anteriorValido){
  line(anteriorX,anteriorY,px,py);
  }
  //Dibujar el punto de la medicion
  strokeWeight(4); //Establece el grosor del trazo
  point(px,py);
  strokeWeight(1);
  
  //Guardar las coordenadas actuales
  anteriorX = px;
  anteriorY = py;
  anteriorValido = true; }else{
  anteriorValido = false; //Si se encuentra direccion invalida
  }
  
  
//Avanzar al siguiente nodo
nodo = nodo.siguiente;
}

}
