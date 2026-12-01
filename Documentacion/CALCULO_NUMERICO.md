# Cálculo numérico — Newton-Raphson

## Problema físico

Temperatura y humedad relativa permiten conocer la presión parcial del vapor. Queremos hallar la temperatura de saturación para estimar el umbral de condensación sobre una superficie fría. No se estima consumo eléctrico, calor total ni se detecta condensación real.

Para T en °C y HR en %, pv = HR/100 × ps(T). ps es la presión de saturación en Pa, obtenida mediante las correlaciones de ASHRAE (Fundamentals 2017, cap. 1, ec. 5 y 6). Los coeficientes se toman de la correlación, no se ajustan a nuestras mediciones. La función `logaritmoPresionSaturacion()` convierte primero a kelvin: T + 273.15. Para el punto triple de agua se usa 0.01 °C; bajo ese punto, la correlación representa saturación sobre hielo (escarcha).

Se plantea f(x) = ln(ps(x)) − ln(pv) = 0. El cero significa que la presión de saturación coincide con la presión de vapor real. El logaritmo permite trabajar con una función más suave. La incógnita x es la temperatura de saturación, no la temperatura del sensor.

## Algoritmo (igual al esquema de Newton-Raphson de clase)

1. Elegimos como valor inicial la temperatura del aire.
2. Evaluamos f(x).
3. Aproximamos la derivada con diferencias centradas: f'(x) ≈ [f(x+δ) − f(x−δ)]/(2δ), δ=0.001 °C. La constante ln(pv) se cancela.
4. Calculamos xNuevo = x − f(x)/f'(x).
5. Repetimos si todavía no convergió. Exigimos cambio <= 0.001 °C y residuo absoluto <= 10^-6. Límite de 30 iteraciones; si hay datos inválidos, derivada casi nula o falla, se devuelve NaN.

No confundas la tolerancia computacional con precisión del DHT22. La pantalla redondea a un decimal; el error físico depende de sensor y ubicación. HR=0 no permite obtener un valor finito. La interfaz compara una temperatura de superficie ingresada manualmente con la raíz; no sustituye medir esa superficie. El cálculo se ejecuta cada vez que llega una lectura, no requiere archivos anteriores.

## Ejemplos de prueba

| T (°C) | HR (%) | Resultado calculado (°C) |
|---:|---:|---:|
| 26 | 80 | 22.2815 |
| 25 | 50 | 13.8640 |
| 25 | 100 | 25.0000 |
| 5 | 40 | -6.6372 (escarcha) |

Con HR=100 %, la raíz debe coincidir con T: es una prueba física conocida. En las pruebas se sustituyó la raíz en la ecuación y se comprobó su residuo para 6100 combinaciones. Además, se comprobó que HR=0 y valores no válidos se rechacen. El resultado aproximado 22.3 °C coincide con la referencia mediante Magnus para 26 °C y 80 %. No se validó aún frente a un higrómetro calibrado ni con una superficie real.

## Fundamento y fuentes

- Material docente: `Ejemplo con Integración y Raices.pptx`, diapositivas 6 y 8 (Newton-Raphson, tolerancia y derivada); TP9, ejercicios 1–4.
- ASHRAE Handbook Fundamentals (2017), cap. 1, ecuaciones 5 y 6. Correlaciones y procedimiento documentados en PsychroLib: https://psychrometrics.github.io/psychrolib/api_docs.html y https://psychrometrics.github.io/psychrolib/_modules/psychrolib.html . El método del proyecto es una implementación didáctica propia con derivada centrada, no una llamada a esa biblioteca externa. Las constantes de la correlación son las publicadas.
- Publicación de PsychroLib: https://doi.org/10.21105/joss.01137

## Dónde está en código

`AnalisisAmbiental.java`: `logaritmoPresionSaturacion`, `calcularDerivada`, `calcularPuntoDeRocio`. `PanelDHT22.pde`: `procesarMensajeArduino` llama al cálculo; `dibujarPanelPrincipal` presenta su resultado y `dibujarAnalisisAmbiental` compara con una superficie manual. Si se modifica el Java, recompilar JAR.

## Qué anotar

El punto de rocío es la temperatura de saturación del aire respecto al agua líquida; bajo el punto triple hablamos de escarcha en esta correlación. Newton-Raphson busca el cero de una función mediante xNuevo=x−f(x)/f'(x). Nuestra función es ln(ps(x))−ln(pv). Se valida con el residuo y la tolerancia; no hace falta memorizar todos los coeficientes, sí entender su origen y dónde se usan.

## Selección del método (TP9)

Se consideraron bisección y Newton-Raphson para hallar el cero de la ecuación de saturación. Bisección es sencilla y robusta si existe un intervalo con cambio de signo, pero converge más lentamente. Newton-Raphson puede converger rápidamente cerca de una raíz simple; requiere derivada, aproximación inicial y control de convergencia. Su complejidad de implementación es media. La regresión lineal permite estimar tendencias y el trapecio integra mediciones en el tiempo, pero no resuelven directamente este problema de raíces. Se conserva Newton-Raphson porque la ecuación física está disponible y se integra con las mediciones reales en Processing, permitido en el PDF del TP9.

Conclusión: permite estimar el umbral térmico de condensación sin sensores adicionales. Las pruebas verifican la solución de la ecuación; no garantizan precisión física. Falta el ejemplo preliminar en C/C++ y la entrega independiente del TP9.
