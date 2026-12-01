#include "ConfiguracionEEPROM.h"
#include <EEPROM.h>

// Nuevas direcciones para no pisar los datos de AMBIENT 1.x.
const int DIRECCION_TEMPERATURA = 112;
const int DIRECCION_HUMEDAD = 113;
const int DIRECCION_MARCA = 114;
const byte MARCA_CONFIGURACION = 42;

// Lee la EEPROM. & permite devolver los dos valores al programa principal.
void cargarLimitesGuardados(int &temperatura, int &humedad) {
  temperatura = 30;
  humedad = 75;
  int temperaturaGuardada = EEPROM.read(DIRECCION_TEMPERATURA);
  int humedadGuardada = EEPROM.read(DIRECCION_HUMEDAD);
  if (EEPROM.read(DIRECCION_MARCA) == MARCA_CONFIGURACION &&
      temperaturaGuardada <= 60 && humedadGuardada <= 100) {
    temperatura = temperaturaGuardada;
    humedad = humedadGuardada;
  }
}

// update escribe solo cuando el byte cambia. La marca se confirma al final.
void guardarLimitesEnEEPROM(int temperatura, int humedad) {
  if (EEPROM.read(DIRECCION_MARCA) == MARCA_CONFIGURACION &&
      EEPROM.read(DIRECCION_TEMPERATURA) == temperatura &&
      EEPROM.read(DIRECCION_HUMEDAD) == humedad) return;
  EEPROM.update(DIRECCION_MARCA, 0);
  EEPROM.update(DIRECCION_TEMPERATURA, temperatura);
  EEPROM.update(DIRECCION_HUMEDAD, humedad);
  EEPROM.update(DIRECCION_MARCA, MARCA_CONFIGURACION);
}
