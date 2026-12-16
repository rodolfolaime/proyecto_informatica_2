//Dibujar el encabezado de la interfaz
void dibujarEncabezado(){

fill(40); //Establece un color gris oscuro para el texto
textSize(28);
text("AMBIENT",20,35);

textSize(16);
text("Sistema de supervision ambiental",20,60); //Dibuja  un texto en una posicion de la ventana

}
///////////////////////////////
//Mostrar las mediciones actuales
void dibujarMediciones(){
fill(40);
textSize(18);
textAlign(CENTER,BASELINE);
text("Temperatura",165,100);
text("Humedad",500,100);
text("Punto de rocio",835,100);

textSize(32);
if(estadoPC== CONECTADO){
  text(actual.temperatura + " ºC",165,140);
  text(actual.humedad + " %",500,140);
  text(actual.puntoRocio + " ºC",835,140);
}else{
text("--",165,140);
text("--",500,140);
text("--",835,140);
}
textAlign(LEFT,BASELINE);
}
//////////////
//Mostrar el estado ambiental
void dibujarEstado(){

textSize(20);
if(estadoPC != CONECTADO){
fill(100);
text("Sin mediciones actuales",20,180);
return;
}
switch(actual.estado){
  case 0:
  fill(100);
  text("INICIANDO",20,180);
  break;
  
  case 1:
  fill(0,150,0);
  text("Normal",20,180);
  break;
   case 2:
  fill(200,150,0);
  text("ADVERTENCIA",20,180);
  break;
  case 3:
  fill(220,0,0);
  text("ALARMA",20,180);
  break;
   case 4:
  fill(220,0,0);
  text("ERROR DEL SENSOR",20,180);
  break; 
}
//Mostrar las causas de alarma
textSize(16);
if(actual.alarmaTemperatura){
  text("Temperatura elevada",20,210);
}
if(actual.alarmaHumedad){
  text("Humedad elevada",350,210);
}
if(actual.alarmaCondensacion){
  text("Riesgo de condensacion",680,210);
}

}
//Dibujar un boton rectangular con texto
void dibujarBoton(int x,int y, int ancho,int alto, String titulo){

  //Dibujar el rectangulo
  stroke(100); //color del contorno o borde
  fill(220); //color interior del boton 
  rect(x,y,ancho,alto); // dibuja el rectangulo
  //Dibujar el texto centrado
  fill(40);
  textSize(16);
  textAlign(CENTER,CENTER);// centra el texto horizontal y vertical
  
  text(titulo, x+ancho/2, y+alto/2);

//Restablecer la alineacion del text
textAlign(LEFT,BASELINE); // mantiene la alineacion / recupera la alineacion alineacion habitual

}

//Dibujar los controles de configuracion
void dibujarConfiguracion(){
  
fill(40);
textSize(18);
text("Configuracion",20,245);
textSize(16);

//Configuracion del limite de temperatura
textAlign(CENTER,BASELINE);
text("Limite de temperatura",102,275);

dibujarBoton(20,290,35,30,"-");

//Centrar el valor entre los botones
textAlign(CENTER,CENTER);
text(limiteTConfig + " ºC",102,305);

dibujarBoton(150,290,35,30,"+");

//Configuracion del limite de humedad
textAlign(CENTER,BASELINE);
text("Limite de humedad",347,275);

dibujarBoton(265,290,35,30,"-");
textAlign(CENTER,CENTER);
text(limiteHConfig + " %",347,305);
dibujarBoton(395,290,35,30,"+");

//Configuracion del limite de superficie
textAlign(CENTER,BASELINE);
text("Temperatura de superficie",592,275);

dibujarBoton(510,290,35,30,"-");
textAlign(CENTER,CENTER);
if (Float.isNaN(superficieConfig)){
  text("Sin definir",592,305);
}else{
text(superficieConfig + " ºC",592,305);
}

dibujarBoton(640,290,35,30,"+");

//Configuracion del intervalo
textAlign(CENTER,BASELINE);
text("Intervalo de medicion",837,275);
dibujarBoton(755,290,35,30,"-");
textAlign(CENTER,CENTER);
text(intervaloConfig + " s",837,305);
dibujarBoton(885,290,35,30,"+");


//Boton para enviar la configuracion a Arduino
dibujarBoton(20,335,180,30,"Aplicar");
textAlign(LEFT, BASELINE);
  //Mostrar los parametros confirmados por Arduino
   if(estadoPC == CONECTADO){
     
     fill(40);
     textSize(14);
     
     text("Arduino: T=" + actual.limiteT +" C | H=" + actual.limiteH +" % | Intervalo=" + actual.intervalo/1000 + " s",220,355);
     
     
   }

}
//Comprobar si el mouse se encuentra dentro de un boton
boolean dentroBoton(int x, int y,int ancho,int alto){

return mouseX >= x && mouseX <= x + ancho && mouseY >= y && mouseY <= y + alto;

}

//Detectar los clics del mouse
//Se ejecuta automaticamente cada vez que presionamos un boton del mouse
 void mousePressed(){
   //Permitir cambios solamente si hay comunicacion
   if(estadoPC != CONECTADO){
     return;
   }
   //Disminuir el limite de temperatura
   if(dentroBoton(20,290,35,30)){
     limiteTConfig= max(1,limiteTConfig - 1);
   }
  //Aumentar el limite de temperatura
     if(dentroBoton(150,290,35,30)){
    limiteTConfig= min(80,limiteTConfig + 1);
   }
   
   
      //Disminuir el limite de humedad
   if(dentroBoton(265,290,35,30)){
    limiteHConfig= max(1,limiteHConfig - 1);
   }
  //Aumentar el limite de humedad
     if(dentroBoton(395,290,35,30)){
   limiteHConfig= min(100,limiteHConfig + 1);
   }
   
   //Disminuir la temperatura de superficie
   if(dentroBoton(510,290,35,30)){
     
     if(Float.isNaN(superficieConfig)){
     superficieConfig = 20;
     }else { 
       superficieConfig = max(-40,superficieConfig - 1);
     }
   }
   
      //Aumentar la temperatura de superficie
   if(dentroBoton(640,290,35,30)){
     
     if(Float.isNaN(superficieConfig)){
     superficieConfig = 20;
     }else{ 
       superficieConfig = min(80, superficieConfig + 1);
     }
   }
   
      //Disminuir el intervalo de medicion
   if(dentroBoton(755,290,35,30)){
     if(intervaloConfig >2){
     intervaloConfig--;
     }
   }
   
      //Aumentar el intervalo de medicion
   if(dentroBoton(885,290,35,30)){
     if(intervaloConfig <60){
       intervaloConfig++;
     }
   }
   //Enviar la configuracion al presionar Aplicar
   if(dentroBoton(20,335,180,30)){
   enviarConfiguracion();   
   }
 
 }
