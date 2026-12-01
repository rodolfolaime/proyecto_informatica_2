# Processing 4 — AMBIENT 2.2

Abrir `PanelDHT22/PanelDHT22.pde` en modo Java. La ventana fija mide 1000 × 680 px. Conectar el puerto de Arduino a 9600 baudios. Cerrar el Monitor Serie antes de abrir el COM. Si no cabe en pantalla, comprobar la resolución antes de modificar coordenadas.

## Dos pestañas

PANEL: valores en vivo, COM, límites, reconocimiento, gráficas de las últimas 100 muestras, cálculo Newton-Raphson, comparación con superficie manual y mensajería. El eje horizontal indica muestras, no segundos exactos. Las mediciones inválidas interrumpen la línea. Hacer clic en el campo de mensajes para escribir; Enter o Enviar transmite el texto. El operador confirma con el pulsador. No hay sensor de superficie ni medición directa de condensación.

HISTORIAL: últimas siete mediciones y cinco eventos; los CSV conservan el historial completo en disco.

Los valores en vivo quedan ocultos si se pierde el enlace, pero los gráficos históricos se conservan. Los CSV aparecen en la carpeta del sketch. No hay TCP/IP ni Python. No se registran mediciones mientras la PC está apagada o desconectada.

## Modificar la biblioteca propia Java

Si editás solo el PDE, no hace falta recompilar el JAR. Si editás `Medicion.java`, `HistorialAmbiental.java` o `AnalisisAmbiental.java`, recompilá el JAR incluido. Necesitás JDK 17 o superior, no solo Processing. Desde CMD de Windows, ubicado en la carpeta `Processing`, con Processing cerrado:

```bat
mkdir compilado
javac --release 17 -d compilado LibInfo2Ambiente\src\info2ambiente\*.java
jar cf PanelDHT22\code\Info2Ambiente.jar -C compilado .
```

Si javac falla, no ejecutar el segundo comando. Volver a abrir Processing después de reemplazar el JAR. No copiar los tres .java a las pestañas del PDE mientras exista el JAR, porque la biblioteca debe tener una sola versión activa.
