package info2ambiente;

/* TP9 — Problema: estimar la temperatura de saturación del vapor de agua
 * a partir de temperatura y humedad relativa para evaluar condensación.
 * Método: Newton-Raphson sobre el logaritmo de la presión de saturación.
 * Fundamento: ASHRAE Handbook Fundamentals 2017, cap. 1, ec. 5 y 6;
 * referencia del procedimiento: https://psychrometrics.github.io/psychrolib/api_docs.html
 * Las ecuaciones usan kelvin y pascales. Bajo el punto triple se emplea
 * saturación respecto del hielo (punto de escarcha, no de rocío líquido).
 * Conclusión: permite estimar un umbral físico, no detectar agua en superficies.
 * El algoritmo y sus pruebas están documentados en Documentacion/CALCULO_NUMERICO.md.
 */
public final class AnalisisAmbiental {
  private static final double TOLERANCIA_TEMPERATURA = 0.001;
  private static final double TOLERANCIA_FUNCION = 0.000001;
  private static final int MAXIMO_ITERACIONES = 30;

  // Evalúa ln(presión de saturación en Pa) según las ecuaciones ASHRAE.
  // Los coeficientes son constantes de la correlación física, no datos del sensor.
  public static double logaritmoPresionSaturacion(double temperaturaCelsius) {
    double temperaturaKelvin = temperaturaCelsius + 273.15;
    double cuadrado = temperaturaKelvin * temperaturaKelvin;
    double cubo = cuadrado * temperaturaKelvin;
    if (temperaturaCelsius <= 0.01) {
      return -5674.5359 / temperaturaKelvin + 6.3925247 - 0.009677843 * temperaturaKelvin
        + 6.2215701e-7 * cuadrado + 2.0747825e-9 * cubo
        - 9.484024e-13 * cubo * temperaturaKelvin + 4.1635019 * Math.log(temperaturaKelvin);
    }
    return -5800.2206 / temperaturaKelvin + 1.3914993 - 0.048640239 * temperaturaKelvin
      + 4.1764768e-5 * cuadrado - 1.4452093e-8 * cubo + 6.5459673 * Math.log(temperaturaKelvin);
  }

  // Derivada numérica centrada de ln(presión de saturación).
  private static double calcularDerivada(double temperatura) {
    double paso = 0.001;
    return (logaritmoPresionSaturacion(temperatura + paso) -
            logaritmoPresionSaturacion(temperatura - paso)) / (2 * paso);
  }

  // Devuelve el punto de rocío/escarcha estimado en °C o NaN si no se puede calcular.
  public static double calcularPuntoDeRocio(double temperaturaAmbiente, double humedadRelativa) {
    if (!Double.isFinite(temperaturaAmbiente) || !Double.isFinite(humedadRelativa) ||
        temperaturaAmbiente < -40 || temperaturaAmbiente > 80 || humedadRelativa <= 0 ||
        humedadRelativa > 100) return Double.NaN;
    // ln(pv) = ln(HR/100) + ln(ps(Tambiente)). No requiere presión atmosférica.
    double logaritmoPresionVapor = Math.log(humedadRelativa / 100.0) +
                                  logaritmoPresionSaturacion(temperaturaAmbiente);
    double temperaturaEstimada = temperaturaAmbiente;
    for (int iteracion = 0; iteracion < MAXIMO_ITERACIONES; iteracion++) {
      // f(T) = ln(ps(T)) - ln(pv). Buscamos que f(T) sea cero.
      double valorFuncion = logaritmoPresionSaturacion(temperaturaEstimada) - logaritmoPresionVapor;
      double derivadaFuncion = calcularDerivada(temperaturaEstimada);
      if (!Double.isFinite(derivadaFuncion) || Math.abs(derivadaFuncion) < 1e-9) return Double.NaN;
      // Newton-Raphson: nueva aproximación = anterior - f / f'.
      double nuevaTemperatura = temperaturaEstimada - valorFuncion / derivadaFuncion;
      if (!Double.isFinite(nuevaTemperatura) || nuevaTemperatura < -100 || nuevaTemperatura > 80)
        return Double.NaN;
      double residuo = logaritmoPresionSaturacion(nuevaTemperatura) - logaritmoPresionVapor;
      if (Math.abs(nuevaTemperatura - temperaturaEstimada) <= TOLERANCIA_TEMPERATURA &&
          Math.abs(residuo) <= TOLERANCIA_FUNCION) return Math.min(nuevaTemperatura, temperaturaAmbiente);
      temperaturaEstimada = nuevaTemperatura;
    }
    return Double.NaN; // No se obtuvo una raíz con la tolerancia pedida.
  }
}
