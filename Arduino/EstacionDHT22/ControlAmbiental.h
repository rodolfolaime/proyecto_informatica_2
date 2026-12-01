#ifndef CONTROL_AMBIENTAL_H
#define CONTROL_AMBIENTAL_H
#include <Arduino.h>

// Enumeración: lista de estados posibles del equipo.
enum EstadoAmbiental { INICIANDO, NORMAL, ADVERTENCIA, ALERTA, ERROR_SENSOR };

// Estructura: agrupa los tres datos de una lectura del DHT22.
struct MedicionAmbiental {
  float temperatura;
  float humedad;
  bool esValida;
};

// Clase: reúne los límites, el estado y las reglas de alarma.
class ControlAmbiental {
private:
  int limiteTemperatura;
  int limiteHumedad;
  EstadoAmbiental estadoActual;
  bool alarmaReconocida;
public:
  ControlAmbiental();
  bool establecerLimites(int nuevaTemperatura, int nuevaHumedad);
  void actualizarEstadoAmbiental(const MedicionAmbiental &medicion);
  bool reconocerAlarma();
  int obtenerLimiteTemperatura() const;
  int obtenerLimiteHumedad() const;
  EstadoAmbiental obtenerEstado() const;
  bool estaAlarmaReconocida() const;
  const char* obtenerNombreEstado() const;
};
#endif
