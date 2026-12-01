package info2ambiente;

// Objeto que representa una trama recibida de Arduino.
public final class Medicion {
  public final long numeroMedicion;
  public final float temperatura;
  public final float humedad;
  public final String estadoAmbiental;
  public final int limiteTemperatura;
  public final int limiteHumedad;

  // Constructor: recibe los datos y los guarda en los atributos del objeto.
  public Medicion(long numeroMedicion, float temperatura, float humedad,
                  String estadoAmbiental, int limiteTemperatura, int limiteHumedad) {
    this.numeroMedicion = numeroMedicion;
    this.temperatura = temperatura;
    this.humedad = humedad;
    this.estadoAmbiental = estadoAmbiental;
    this.limiteTemperatura = limiteTemperatura;
    this.limiteHumedad = limiteHumedad;
  }

  // Determina si es una lectura física válida, no un error de sensor.
  public boolean esValida() {
    return Float.isFinite(temperatura) && temperatura >= -40 && temperatura <= 80 &&
           Float.isFinite(humedad) && humedad >= 0 && humedad <= 100;
  }

  // Separa la trama DATA por comas, convierte tipos y valida el contenido.
  public static Medicion interpretarMensajeSerial(String mensaje) {
    if (mensaje == null) return null;
    String[] campos = mensaje.trim().split(",", -1);
    if (campos.length != 7 || !campos[0].equals("DATA")) return null;
    try {
      long numero = Long.parseLong(campos[1]);
      float temperatura = Float.parseFloat(campos[2]);
      float humedad = Float.parseFloat(campos[3]);
      String estado = campos[4];
      int limiteTemperatura = Integer.parseInt(campos[5]);
      int limiteHumedad = Integer.parseInt(campos[6]);
      if (numero < 0 || limiteTemperatura < 0 || limiteTemperatura > 60 ||
          limiteHumedad < 0 || limiteHumedad > 100) return null;
      Medicion medicion = new Medicion(numero, temperatura, humedad, estado, limiteTemperatura, limiteHumedad);
      if (estado.equals("ERROR")) {
        return Float.isNaN(temperatura) && Float.isNaN(humedad) ? medicion : null;
      }
      if (!estado.equals("NORMAL") && !estado.equals("ADVERTENCIA") && !estado.equals("ALERTA")) return null;
      return medicion.esValida() ? medicion : null;
    } catch (NumberFormatException error) {
      return null;
    }
  }
}
