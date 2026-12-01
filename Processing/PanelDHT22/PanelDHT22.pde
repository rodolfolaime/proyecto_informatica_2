// AMBIENT 2.2 — Aplicación de escritorio en Processing (modo Java).
import processing.serial.*;
import info2ambiente.*;
import java.io.File;
import java.io.IOException;
import java.util.ArrayList;
import java.time.LocalDateTime;
import java.time.format.DateTimeFormatter;

// Variables de comunicación, datos y configuración de la interfaz.
Serial puertoArduino;
String[] puertosDisponibles = new String[0];
int puertoSeleccionado = 0;
HistorialAmbiental historial;
ArrayList<Medicion> medicionesRecientes = new ArrayList<Medicion>();
ArrayList<String> eventosRecientes = new ArrayList<String>();
Medicion medicionActual;
int limiteTemperaturaPropuesto = 30, limiteHumedadPropuesto = 75;
boolean limitesRecibidos = false;
boolean esperandoConfirmacion = false;
int tiempoEnvioLimites = 0;
int tiempoConexion = 0, tiempoUltimaMedicion = 0;
String ultimoEstadoAmbiental = "";
String mensajeUsuario = "Seleccionar puerto y conectar Arduino";
double puntoDeRocio = Double.NaN;
float temperaturaSuperficie = 20;
final int MAXIMO_MEDICIONES = 100;
final int MAXIMO_EVENTOS = 5;

// Máquina de estados de la PC: incluye estados propios de comunicación.
enum EstadoAplicacion { DESCONECTADO, ESPERANDO, SIN_DATOS, NORMAL, ADVERTENCIA, ALERTA, ERROR_SENSOR }
EstadoAplicacion estadoAplicacion = EstadoAplicacion.DESCONECTADO;
int pestanaActual = 0;
String[] nombresPestanas = {"PANEL", "HISTORIAL"};
String textoMensaje = "", ultimoMensaje = "", estadoMensaje = "Sin mensajes enviados";
boolean escribiendoMensaje = false;
boolean esperandoLectura = false;
boolean esperandoRecepcion = false;
int tiempoEnvioMensaje = 0;
final int COLOR_FONDO = 0xff101827, COLOR_PANEL = 0xff1c293b;
final int COLOR_TEXTO = 0xffedf4ff, COLOR_SECUNDARIO = 0xffb0c5df;
final int COLOR_AZUL = 0xff49b0ee, COLOR_VERDE = 0xff42c58b;
final int COLOR_AMARILLO = 0xffffcf75, COLOR_ROJO = 0xfff2747b;

// Crea la ventana y recupera los registros de ejecuciones anteriores.
void setup() {
  size(1000, 680);
  surface.setTitle("AMBIENT | Supervision ambiental");
  textFont(createFont("Arial", 15));
  try {
    historial = new HistorialAmbiental(new File(sketchPath("")));
    medicionesRecientes = historial.recuperarMediciones(MAXIMO_MEDICIONES);
    eventosRecientes = historial.recuperarEventos(MAXIMO_EVENTOS);
  } catch (IOException error) { mensajeUsuario = "Error al abrir historial: " + error.getMessage(); }
  actualizarListaPuertos();
}

// Se ejecuta repetidamente: recibe datos, cambia estados y dibuja la pantalla.
void draw() {
  recibirDatosArduino();
  actualizarEstadoAplicacion();
  background(COLOR_FONDO);
  dibujarEncabezado();
  switch (pestanaActual) {
    case 0: dibujarPanelPrincipal(); break;
    case 1: dibujarHistorial(); break;
  }
  fill(COLOR_SECUNDARIO); textSize(13);
  text(mensajeUsuario, 24, 665);
}

// Busca los puertos COM disponibles; la selección empieza en el primero.
void actualizarListaPuertos() {
  puertosDisponibles = Serial.list();
  puertoSeleccionado = 0;
}

// Abre el puerto a 9600 baudios. Arduino UNO suele reiniciarse al abrirlo.
void conectarArduino() {
  if (puertosDisponibles.length == 0) { mensajeUsuario = "No hay puertos disponibles"; return; }
  try {
    puertoArduino = new Serial(this, puertosDisponibles[puertoSeleccionado], 9600);
    puertoArduino.clear();
    tiempoConexion = millis();
    medicionActual = null;
    limitesRecibidos = false;
    esperandoConfirmacion = false;
    ultimoEstadoAmbiental = "";
    mensajeUsuario = "Puerto abierto. Esperando primera medicion...";
  } catch (Exception error) {
    puertoArduino = null;
    mensajeUsuario = "No se pudo abrir el puerto: " + error.getMessage();
  }
}

// Cierra el enlace sin borrar archivos ni gráficos anteriores.
void desconectarArduino() {
  if (puertoArduino != null) puertoArduino.stop();
  puertoArduino = null;
  medicionActual = null;
  puntoDeRocio = Double.NaN;
  limitesRecibidos = false;
  esperandoConfirmacion = false;
  cancelarEsperaMensaje();
  mensajeUsuario = "Arduino desconectado";
}

// Envía una orden de texto terminada en salto de línea.
void enviarComandoArduino(String comando) {
  if (puertoArduino == null || !limitesRecibidos || estadoAplicacion == EstadoAplicacion.SIN_DATOS) {
    mensajeUsuario = "Primero conectar y esperar datos validos del enlace"; return;
  }
  try { puertoArduino.write(comando + "\n"); mensajeUsuario = "Enviado: " + comando; }
  catch (Exception error) { desconectarArduino(); mensajeUsuario = "Error enviando comando"; }
}

// Lee líneas completas sin bloquear. Se llama desde draw, no desde otro hilo.
void recibirDatosArduino() {
  if (puertoArduino == null) return;
  try {
    while (puertoArduino.available() > 0) {
      String linea = puertoArduino.readStringUntil('\n');
      if (linea == null) break; // Todavía falta el final del mensaje.
      procesarMensajeArduino(linea.trim());
    }
  } catch (Exception error) { desconectarArduino(); mensajeUsuario = "Error de comunicacion serial"; }
}

// Diferencia reinicios, eventos, errores y tramas con mediciones.
void procesarMensajeArduino(String mensaje) {
  if (mensaje.equals("MSG_OK")) {
    esperandoRecepcion = false;
    esperandoLectura = true;
    estadoMensaje = "Recibido en LCD. Esperando pulsador";
    registrarEvento("MENSAJE RECIBIDO EN LCD");
    return;
  }
  if (mensaje.equals("RESP,LEIDO")) {
    esperandoRecepcion = false;
    esperandoLectura = false;
    estadoMensaje = "Lectura confirmada por el operador";
    registrarEvento("MENSAJE CONFIRMADO POR PULSADOR");
    return;
  }
  if (mensaje.startsWith("ERR,MSG_")) {
    esperandoRecepcion = false;
    esperandoLectura = mensaje.equals("ERR,MSG_OCUPADO");
    estadoMensaje = esperandoLectura ? "LCD ocupado: confirmar mensaje anterior" : "Mensaje rechazado";
    return;
  }
  if (mensaje.startsWith("READY,")) {
    cancelarEsperaMensaje();
    medicionActual = null;
    limitesRecibidos = false;
    esperandoConfirmacion = false;
    tiempoConexion = millis();
    ultimoEstadoAmbiental = "";
    return;
  }
  if (mensaje.startsWith("EVENT,")) {
    registrarEvento(mensaje.substring(6));
    mensajeUsuario = mensaje;
    return;
  }
  if (mensaje.startsWith("ERR,")) {
    esperandoConfirmacion = false;
    mensajeUsuario = mensaje;
    return;
  }
  Medicion nuevaMedicion = Medicion.interpretarMensajeSerial(mensaje);
  if (nuevaMedicion == null) return;
  medicionActual = nuevaMedicion;
  tiempoUltimaMedicion = millis();
  if (!limitesRecibidos) {
    limiteTemperaturaPropuesto = nuevaMedicion.limiteTemperatura;
    limiteHumedadPropuesto = nuevaMedicion.limiteHumedad;
    mensajeUsuario = "Recibiendo datos de Arduino";
    limitesRecibidos = true;
  }
  if (esperandoConfirmacion && nuevaMedicion.limiteTemperatura == limiteTemperaturaPropuesto &&
      nuevaMedicion.limiteHumedad == limiteHumedadPropuesto) {
    esperandoConfirmacion = false;
    mensajeUsuario = "Limites confirmados por Arduino";
  }
  // Calcula con la medición actual, no con el historial.
  puntoDeRocio = AnalisisAmbiental.calcularPuntoDeRocio(nuevaMedicion.temperatura, nuevaMedicion.humedad);
  medicionesRecientes.add(nuevaMedicion);
  if (medicionesRecientes.size() > MAXIMO_MEDICIONES) medicionesRecientes.remove(0);
  try { if (historial != null) historial.guardarMedicion(fechaHoraActual(), nuevaMedicion); }
  catch (IOException error) { mensajeUsuario = "Error guardando medicion: " + error.getMessage(); }
  if (!nuevaMedicion.estadoAmbiental.equals(ultimoEstadoAmbiental)) {
    registrarEvento("ESTADO " + nuevaMedicion.estadoAmbiental);
    ultimoEstadoAmbiental = nuevaMedicion.estadoAmbiental;
  }
}

// Guarda un evento en disco y conserva los últimos cinco para la pantalla.
void registrarEvento(String descripcion) {
  String fecha = fechaHoraActual();
  eventosRecientes.add(fecha + "  " + descripcion);
  if (eventosRecientes.size() > MAXIMO_EVENTOS) eventosRecientes.remove(0);
  try { if (historial != null) historial.guardarEvento(fecha, descripcion); }
  catch (IOException error) { mensajeUsuario = "Error guardando evento: " + error.getMessage(); }
}

// Genera una fecha ordenable y sin comas para escribir en CSV.
String fechaHoraActual() {
  return LocalDateTime.now().format(DateTimeFormatter.ofPattern("yyyy-MM-dd HH:mm:ss"));
}

// Determina el estado propio de la aplicación, independiente de los LED físicos.
void actualizarEstadoAplicacion() {
  if (esperandoRecepcion && millis() - tiempoEnvioMensaje > 5000) {
    esperandoRecepcion = false;
    estadoMensaje = "Sin confirmacion de recepcion. Se puede reintentar";
  }
  if (esperandoConfirmacion && millis() - tiempoEnvioLimites > 8000) {
    esperandoConfirmacion = false;
    mensajeUsuario = "No se confirmaron los limites. Revisar conexion";
  }
  if (puertoArduino == null) estadoAplicacion = EstadoAplicacion.DESCONECTADO;
  else if (medicionActual == null) {
    if (millis() - tiempoConexion > 9000) estadoAplicacion = EstadoAplicacion.SIN_DATOS;
    else estadoAplicacion = EstadoAplicacion.ESPERANDO;
  } else if (millis() - tiempoUltimaMedicion > 9000) estadoAplicacion = EstadoAplicacion.SIN_DATOS;
  else if (medicionActual.estadoAmbiental.equals("ERROR")) estadoAplicacion = EstadoAplicacion.ERROR_SENSOR;
  else estadoAplicacion = EstadoAplicacion.valueOf(medicionActual.estadoAmbiental);
}

// Comprueba que el dato mostrado sea reciente y válido, no una lectura histórica.
boolean hayMedicionValidaEnVivo() {
  return medicionActual != null && medicionActual.esValida() &&
    puertoArduino != null && estadoAplicacion != EstadoAplicacion.SIN_DATOS;
}

// Elige el color de un estado para mostrarlo en pantalla.
int obtenerColorEstado() {
  switch (estadoAplicacion) {
    case NORMAL: return COLOR_VERDE;
    case ALERTA: case ERROR_SENSOR: case SIN_DATOS: return COLOR_ROJO;
    case ADVERTENCIA: case ESPERANDO: return COLOR_AMARILLO;
    default: return COLOR_SECUNDARIO;
  }
}

// Dibuja una tarjeta con fondo y título; las coordenadas se expresan en píxeles.
void dibujarTarjeta(float posicionX, float posicionY, float ancho, float alto, String titulo) {
  noStroke(); fill(COLOR_PANEL); rect(posicionX, posicionY, ancho, alto, 10);
  fill(COLOR_SECUNDARIO); textSize(15); text(titulo, posicionX + 15, posicionY + 25);
}

// Dibuja un botón: el clic se detecta aparte en mousePressed().
void dibujarBoton(float posicionX, float posicionY, float ancho, float alto, String etiqueta) {
  fill(0xff30445c); noStroke(); rect(posicionX, posicionY, ancho, alto, 7);
  fill(COLOR_TEXTO); textSize(14); textAlign(CENTER, CENTER);
  text(etiqueta, posicionX + ancho/2, posicionY + alto/2);
  textAlign(LEFT, BASELINE);
}

// Dibuja una magnitud numérica grande dentro de una tarjeta.
void dibujarIndicador(float posicionX, float posicionY, String titulo, String valor, int colorValor) {
  dibujarTarjeta(posicionX, posicionY, 304, 90, titulo);
  fill(colorValor); textSize(36); text(valor, posicionX + 15, posicionY + 70);
}

// Cabecera y selector de dos pestañas.
void dibujarEncabezado() {
  fill(COLOR_TEXTO); textSize(30); text("AMBIENT", 24, 39);
  fill(COLOR_SECUNDARIO); textSize(13); text("SUPERVISION AMBIENTAL", 26, 61);
  fill(obtenerColorEstado()); textSize(17); text(estadoAplicacion.toString(), 770, 41);
  for (int indice = 0; indice < nombresPestanas.length; indice++) {
    dibujarBoton(24 + indice * 482, 78, 470, 42, nombresPestanas[indice]);
    if (indice == pestanaActual) { fill(COLOR_AZUL); rect(24 + indice * 482, 116, 470, 4); }
  }
}

// Muestra mediciones, gráficas, límites, conexión y mensajería en una sola vista.
void dibujarPanelPrincipal() {
  boolean datoValido = hayMedicionValidaEnVivo();
  boolean resultadoValido = datoValido && Double.isFinite(puntoDeRocio);
  dibujarIndicador(24, 138, "Temperatura", datoValido ? nf(medicionActual.temperatura, 0, 1) + " °C" : "--", COLOR_AMARILLO);
  dibujarIndicador(348, 138, "Humedad relativa", datoValido ? nf(medicionActual.humedad, 0, 1) + " %" : "--", COLOR_AZUL);
  String titulo = resultadoValido && puntoDeRocio < 0.01 ? "Punto de escarcha | Newton-Raphson" : "Punto de rocio | Newton-Raphson";
  dibujarIndicador(672, 138, titulo, resultadoValido ? nf((float)puntoDeRocio, 0, 1) + " °C" : "--", COLOR_VERDE);
  dibujarGrafico(24, 240, "Temperatura (°C) | ultimas muestras", true);
  dibujarGrafico(510, 240, "Humedad (%) | ultimas muestras", false);

  dibujarTarjeta(24, 398, 466, 145, "Limites de alarma");
  fill(COLOR_TEXTO); textSize(15);
  text("Temperatura: " + limiteTemperaturaPropuesto + " °C", 40, 452);
  text("Humedad: " + limiteHumedadPropuesto + " %", 40, 486);
  dibujarBoton(205, 431, 34, 28, "-"); dibujarBoton(245, 431, 34, 28, "+");
  dibujarBoton(205, 465, 34, 28, "-"); dibujarBoton(245, 465, 34, 28, "+");
  dibujarBoton(294, 431, 178, 28, esperandoConfirmacion ? "Esperando..." : "Guardar limites");
  dibujarBoton(294, 465, 178, 28, "Reconocer alarma");
  fill(COLOR_SECUNDARIO); textSize(13);
  String activos = limitesRecibidos ? medicionActual.limiteTemperatura + " °C / " + medicionActual.limiteHumedad + " %" : "--";
  text("Limites activos: " + activos, 40, 525);

  dibujarTarjeta(24, 553, 466, 93, "Conexion USB | 9600 baudios");
  String nombrePuerto = puertosDisponibles.length == 0 ? "Sin puertos" : puertosDisponibles[puertoSeleccionado];
  fill(COLOR_TEXTO); textSize(14); text(nombrePuerto, 40, 615);
  dibujarBoton(145, 594, 98, 30, "Actualizar");
  dibujarBoton(250, 594, 98, 30, "Otro puerto");
  dibujarBoton(355, 594, 117, 30, puertoArduino == null ? "Conectar" : "Desconectar");
  dibujarMensajes();
  dibujarAnalisisAmbiental();
}

// Dibuja dos series: el eje X representa muestras (no segundos exactos).
void dibujarGrafico(float posicionX, float posicionY, String titulo, boolean graficarTemperatura) {
  dibujarTarjeta(posicionX, posicionY, 466, 146, titulo);
  float minimo = graficarTemperatura ? 100 : 0;
  float maximo = graficarTemperatura ? -100 : 100;
  if (graficarTemperatura) {
    for (Medicion medicion : medicionesRecientes) if (medicion.esValida()) {
      minimo = min(minimo, medicion.temperatura); maximo = max(maximo, medicion.temperatura);
    }
    if (maximo < minimo) { minimo = 0; maximo = 40; }
    minimo -= 1; maximo += 1;
  }
  float inicioX = posicionX + 60, finX = posicionX + 446, inicioY = posicionY + 40, finY = posicionY + 125;
  stroke(COLOR_SECUNDARIO); line(inicioX, inicioY, inicioX, finY); line(inicioX, finY, finX, finY);
  fill(COLOR_SECUNDARIO); textSize(12); text(nf(maximo, 0, 1), posicionX + 12, inicioY+4); text(nf(minimo, 0, 1), posicionX + 12, finY);
  stroke(graficarTemperatura ? COLOR_AMARILLO : COLOR_AZUL); strokeWeight(2);
  float anteriorX = 0, anteriorY = 0;
  boolean hayAnterior = false;
  for (int indice = 0; indice < medicionesRecientes.size(); indice++) {
    Medicion medicion = medicionesRecientes.get(indice);
    if (!medicion.esValida()) { hayAnterior = false; continue; }
    float valor = graficarTemperatura ? medicion.temperatura : medicion.humedad;
    float muestraX = map(indice, 0, max(1, medicionesRecientes.size()-1), inicioX, finX);
    float valorY = map(valor, minimo, maximo, finY, inicioY);
    if (hayAnterior) line(anteriorX, anteriorY, muestraX, valorY);
    point(muestraX, valorY);
    anteriorX = muestraX; anteriorY = valorY; hayAnterior = true;
  }
  strokeWeight(1); noStroke();
}

// Presenta las últimas mediciones recuperadas y los últimos eventos de los CSV.
void dibujarHistorial() {
  dibujarTarjeta(24, 138, 952, 264, "Mediciones recientes | historial CSV");
  fill(COLOR_SECUNDARIO); textSize(14);
  text("Muestra", 40, 192); text("Temperatura", 215, 192);
  text("Humedad", 420, 192); text("Estado", 610, 192);
  int primeraMuestra = max(0, medicionesRecientes.size()-7);
  for (int indice = primeraMuestra; indice < medicionesRecientes.size(); indice++) {
    Medicion medicion = medicionesRecientes.get(indice);
    int fila = 221 + (indice - primeraMuestra)*25;
    fill(COLOR_TEXTO); textSize(14);
    text("" + medicion.numeroMedicion, 40, fila);
    text(medicion.esValida() ? nf(medicion.temperatura, 0, 1) + " °C" : "--", 215, fila);
    text(medicion.esValida() ? nf(medicion.humedad, 0, 1) + " %" : "--", 420, fila);
    text(medicion.estadoAmbiental, 610, fila);
  }
  if (medicionesRecientes.isEmpty()) text("Sin mediciones guardadas", 40, 221);
  dibujarTarjeta(24, 414, 952, 232, "Eventos recientes | alarmas y mensajes");
  fill(COLOR_TEXTO); textSize(14);
  for (int indice = 0; indice < eventosRecientes.size(); indice++)
    text(eventosRecientes.get(indice), 40, 464 + indice * 28);
  if (eventosRecientes.isEmpty()) text("Sin eventos guardados", 40, 464);
  fill(COLOR_SECUNDARIO); textSize(13);
  text("Los archivos CSV conservan todos los registros en la carpeta del programa.", 40, 630);
}

// Compara el umbral calculado con una temperatura de superficie ingresada a mano.
void dibujarAnalisisAmbiental() {
  dibujarTarjeta(510, 553, 466, 93, "Superficie manual (no medida por el sensor)");
  fill(COLOR_TEXTO); textSize(14);
  text(nf(temperaturaSuperficie, 0, 0) + " °C", 526, 603);
  dibujarBoton(595, 583, 32, 25, "-"); dibujarBoton(633, 583, 32, 25, "+");
  boolean valido = hayMedicionValidaEnVivo() && Double.isFinite(puntoDeRocio);
  fill(COLOR_SECUNDARIO); textSize(13);
  text(valido ? (temperaturaSuperficie <= puntoDeRocio ? "Posible condensacion o escarcha" : "Superficie por encima del umbral") : "Sin lectura valida para comparar", 526, 631);
}

// Devuelve true cuando el cursor está dentro del rectángulo de un botón.
boolean clicDentro(float posicionX, float posicionY, float ancho, float alto) {
  return mouseX >= posicionX && mouseX <= posicionX + ancho && mouseY >= posicionY && mouseY <= posicionY + alto;
}

// Evento de Processing: selecciona la vista o ejecuta la acción del botón.
void mousePressed() {
  escribiendoMensaje = false;
  for (int indice = 0; indice < nombresPestanas.length; indice++) {
    if (clicDentro(24 + indice*482, 78, 470, 42)) { pestanaActual = indice; return; }
  }
  if (pestanaActual != 0) return;
  if (clicDentro(145, 594, 98, 30) && puertoArduino == null) actualizarListaPuertos();
  if (clicDentro(250, 594, 98, 30) && puertoArduino == null && puertosDisponibles.length > 0)
    puertoSeleccionado = (puertoSeleccionado + 1) % puertosDisponibles.length;
  if (clicDentro(355, 594, 117, 30)) {
    if (puertoArduino == null) conectarArduino(); else desconectarArduino();
  }
  if (!esperandoConfirmacion) {
    if (clicDentro(205, 431, 34, 28)) limiteTemperaturaPropuesto = max(0, limiteTemperaturaPropuesto-1);
    if (clicDentro(245, 431, 34, 28)) limiteTemperaturaPropuesto = min(60, limiteTemperaturaPropuesto+1);
    if (clicDentro(205, 465, 34, 28)) limiteHumedadPropuesto = max(0, limiteHumedadPropuesto-1);
    if (clicDentro(245, 465, 34, 28)) limiteHumedadPropuesto = min(100, limiteHumedadPropuesto+1);
    if (clicDentro(294, 431, 178, 28) && puertoArduino != null && limitesRecibidos && estadoAplicacion != EstadoAplicacion.SIN_DATOS) {
      enviarComandoArduino("SET," + limiteTemperaturaPropuesto + "," + limiteHumedadPropuesto);
      if (puertoArduino != null) { esperandoConfirmacion = true; tiempoEnvioLimites = millis(); }
    }
  }
  if (clicDentro(294, 465, 178, 28)) enviarComandoArduino("ACK");
  if (clicDentro(526, 434, 320, 32)) escribiendoMensaje = true;
  if (clicDentro(854, 434, 106, 32)) enviarMensajeLCD();
  if (clicDentro(595, 583, 32, 25)) temperaturaSuperficie = max(-40, temperaturaSuperficie-1);
  if (clicDentro(633, 583, 32, 25)) temperaturaSuperficie = min(80, temperaturaSuperficie+1);
}

// Restablece la espera al perder la conexión o reiniciarse la placa.
void cancelarEsperaMensaje() {
  if (esperandoRecepcion || esperandoLectura) estadoMensaje = "Conexion interrumpida: lectura no confirmada";
  esperandoRecepcion = false;
  esperandoLectura = false;
}

// Envía hasta 32 caracteres ASCII; admite un solo mensaje pendiente.
void enviarMensajeLCD() {
  if (esperandoLectura || esperandoRecepcion || textoMensaje.trim().isEmpty()) return;
  if (puertoArduino == null || !limitesRecibidos || estadoAplicacion == EstadoAplicacion.SIN_DATOS) {
    estadoMensaje = "Conectar Arduino y esperar mediciones"; return;
  }
  enviarComandoArduino("MSG," + textoMensaje.trim());
  if (puertoArduino == null) return;
  ultimoMensaje = textoMensaje.trim();
  textoMensaje = "";
  esperandoRecepcion = true;
  tiempoEnvioMensaje = millis();
  estadoMensaje = "Enviado. Esperando recepcion del Arduino";
  registrarEvento("MENSAJE ENVIADO: " + ultimoMensaje);
}

// Captura el teclado al seleccionar el campo de mensaje; Enter envía y Retroceso borra.
void keyPressed() {
  if (pestanaActual != 0 || !escribiendoMensaje) return;
  if (key == ENTER || key == RETURN) enviarMensajeLCD();
  else if (key == BACKSPACE && textoMensaje.length() > 0)
    textoMensaje = textoMensaje.substring(0, textoMensaje.length()-1);
  else if (key >= 32 && key <= 126 && key != ',' && key != '"' && textoMensaje.length() < 32)
    textoMensaje += key;
}

// Muestra el texto a enviar, el último envío y la respuesta del operador.
void dibujarMensajes() {
  dibujarTarjeta(510, 398, 466, 145, "Mensajes al LCD | max. 32 caracteres ASCII");
  fill(escribiendoMensaje ? 0xff263d54 : COLOR_FONDO); rect(526, 434, 320, 32, 5);
  fill(COLOR_TEXTO); textSize(textoMensaje.length() > 24 ? 10 : 13);
  text(textoMensaje.isEmpty() ? "Clic aqui para escribir (sin acentos)" : textoMensaje, 534, 455);
  dibujarBoton(854, 434, 106, 32, esperandoLectura || esperandoRecepcion ? "Esperando..." : "Enviar");
  fill(COLOR_SECUNDARIO); textSize(13);
  text("PC: " + (ultimoMensaje.isEmpty() ? "--" : ultimoMensaje), 526, 486);
  fill(COLOR_AZUL); textSize(13); text(estadoMensaje, 526, 508);
  fill(COLOR_SECUNDARIO); textSize(12);
  text(textoMensaje.length() + "/32 | Enter envia | Pulsador confirma lectura", 526, 530);
}
