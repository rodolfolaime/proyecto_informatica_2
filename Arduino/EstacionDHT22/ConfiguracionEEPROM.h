#ifndef CONFIGURACION_EEPROM_H
#define CONFIGURACION_EEPROM_H
#include <Arduino.h>

// Biblioteca propia: funciones para conservar los límites sin alimentación.
void cargarLimitesGuardados(int &temperatura, int &humedad);
void guardarLimitesEnEEPROM(int temperatura, int humedad);
#endif
