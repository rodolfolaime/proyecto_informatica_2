package info2ambiente;
import java.io.*;
import java.util.ArrayList;

// Biblioteca propia: administra archivos CSV y recupera las últimas mediciones.
public final class HistorialAmbiental {
  private final File archivoMediciones;
  private final File archivoEventos;

  // Constructor: crea encabezados solo cuando el archivo es nuevo o está vacío.
  public HistorialAmbiental(File carpeta) throws IOException {
    archivoMediciones = new File(carpeta, "historial_mediciones.csv");
    archivoEventos = new File(carpeta, "eventos.csv");
    if (archivoMediciones.length() == 0)
      agregarLinea(archivoMediciones, "fecha_hora,secuencia,temperatura_c,humedad_pct,estado,limite_t,limite_h");
    if (archivoEventos.length() == 0) agregarLinea(archivoEventos, "fecha_hora,evento");
  }

  // FileWriter con true escribe al final (append). try cierra el archivo automáticamente.
  private void agregarLinea(File archivo, String texto) throws IOException {
    try (BufferedWriter escritor = new BufferedWriter(new FileWriter(archivo, true))) {
      escritor.write(texto);
      escritor.newLine();
    }
  }

  // Convierte una medición en una fila CSV, incluyendo su fecha y límites.
  public void guardarMedicion(String fechaHora, Medicion medicion) throws IOException {
    agregarLinea(archivoMediciones, fechaHora + "," + medicion.numeroMedicion + "," +
      medicion.temperatura + "," + medicion.humedad + "," + medicion.estadoAmbiental + "," +
      medicion.limiteTemperatura + "," + medicion.limiteHumedad);
  }

  // Guarda una descripción de alarma, recuperación, cambio de límites o reconocimiento.
  public void guardarEvento(String fechaHora, String descripcion) throws IOException {
    agregarLinea(archivoEventos, fechaHora + "," + descripcion.replace(',', ' '));
  }

  // Lee el archivo existente sin modificarlo y conserva como máximo N objetos en RAM.
  public ArrayList<Medicion> recuperarMediciones(int cantidadMaxima) throws IOException {
    ArrayList<Medicion> mediciones = new ArrayList<Medicion>();
    try (BufferedReader lector = new BufferedReader(new FileReader(archivoMediciones))) {
      String fila;
      while ((fila = lector.readLine()) != null) {
        int primeraComa = fila.indexOf(',');
        if (primeraComa < 0 || fila.startsWith("fecha_hora")) continue;
        Medicion medicion = Medicion.interpretarMensajeSerial("DATA," + fila.substring(primeraComa + 1));
        if (medicion != null) {
          mediciones.add(medicion);
          if (mediciones.size() > cantidadMaxima) mediciones.remove(0);
        }
      }
    }
    return mediciones;
  }

  // Lee las últimas filas de eventos para mostrarlas en la interfaz.
  public ArrayList<String> recuperarEventos(int cantidadMaxima) throws IOException {
    ArrayList<String> eventos = new ArrayList<String>();
    try (BufferedReader lector = new BufferedReader(new FileReader(archivoEventos))) {
      String fila;
      while ((fila = lector.readLine()) != null) {
        if (fila.startsWith("fecha_hora")) continue;
        eventos.add(fila);
        if (eventos.size() > cantidadMaxima) eventos.remove(0);
      }
    }
    return eventos;
  }
}
