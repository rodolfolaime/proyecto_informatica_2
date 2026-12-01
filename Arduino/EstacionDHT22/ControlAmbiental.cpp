#include "ControlAmbiental.h"

// Constructor: fija los valores iniciales cuando se crea el objeto.
ControlAmbiental::ControlAmbiental() {
  limiteTemperatura = 30;
  limiteHumedad = 75;
  estadoActual = INICIANDO;
  alarmaReconocida = false;
}

// Valida los dos límites antes de cambiar cualquiera de ellos.
bool ControlAmbiental::establecerLimites(int nuevaTemperatura, int nuevaHumedad) {
  if (nuevaTemperatura < 0 || nuevaTemperatura > 60 || nuevaHumedad < 0 || nuevaHumedad > 100) {
    return false;
  }
  limiteTemperatura = nuevaTemperatura;
  limiteHumedad = nuevaHumedad;
  alarmaReconocida = false;
  return true;
}

// Máquina de estados: decide el estado a partir de la lectura y el estado anterior.
void ControlAmbiental::actualizarEstadoAmbiental(const MedicionAmbiental &medicion) {
  if (!medicion.esValida) {
    estadoActual = ERROR_SENSOR;
    alarmaReconocida = false;
    return;
  }
  bool superaLimites = medicion.temperatura > limiteTemperatura || medicion.humedad > limiteHumedad;
  // Histéresis: si ya había alarma, exige bajar un poco más para salir de ella.
  bool mantenerAlarma = estadoActual == ALERTA &&
    (medicion.temperatura > limiteTemperatura - 0.5f || medicion.humedad > limiteHumedad - 2.0f);
  if (superaLimites || mantenerAlarma) {
    estadoActual = ALERTA;
  } else {
    alarmaReconocida = false;
    bool cercaDelLimite = medicion.temperatura >= limiteTemperatura - 2.0f ||
                          medicion.humedad >= limiteHumedad - 10.0f;
    if (cercaDelLimite) estadoActual = ADVERTENCIA;
    else estadoActual = NORMAL;
  }
}

// Reconoce una alarma activa sin borrar la condición de alarma.
bool ControlAmbiental::reconocerAlarma() {
  if (estadoActual != ALERTA || alarmaReconocida) return false;
  alarmaReconocida = true;
  return true;
}

// Devuelve el límite de temperatura; const indica que no modifica el objeto.
int ControlAmbiental::obtenerLimiteTemperatura() const { return limiteTemperatura; }
// Devuelve el límite de humedad.
int ControlAmbiental::obtenerLimiteHumedad() const { return limiteHumedad; }
// Devuelve el estado actual.
EstadoAmbiental ControlAmbiental::obtenerEstado() const { return estadoActual; }
// Informa si se reconoció la alarma activa.
bool ControlAmbiental::estaAlarmaReconocida() const { return alarmaReconocida; }

// Convierte un estado enumerado en un texto para LCD y puerto serie.
const char* ControlAmbiental::obtenerNombreEstado() const {
  switch (estadoActual) {
    case INICIANDO: return "INICIANDO";
    case NORMAL: return "NORMAL";
    case ADVERTENCIA: return "ADVERTENCIA";
    case ALERTA: return "ALERTA";
    default: return "ERROR";
  }
}
