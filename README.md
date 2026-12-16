# Generación y análisis de señales mediante un sistema SoC

Este repositorio se ha creado y organizado con la ayuda de Codex.

## 1. Descripción general

El sistema genera una señal periódica y mide su nivel medio y frecuencia. Las dos aplicaciones utilizan la misma configuración de la FPGA. La aplicación básica reproduce una rampa y la avanzada permite cambiar la señal por UART.

## 2. Objetivos

Integrar dos interfaces serie de conversión con el procesador ARM, mantener la cadencia de muestreo en hardware y controlar la generación desde C. La comparación entre el periodo programado y el medido permite comprobar el recorrido de la señal.

## 3. Material

Zybo Z7-10, Pmod DA2, Pmod AD1, cable USB de programación y UART, cableado para unir la salida analógica del DA2 con la entrada del AD1 y un PC con terminal serie. Las lecturas que se documentan proceden de Termite y de las simulaciones.

## 4. Entorno

Vivado y Vitis 2019.2, VHDL, C para Cortex-A9 y Termite. El dispositivo es el XC7Z010-1CLG400. Se recomienda una ruta de trabajo corta en Windows por la longitud de los nombres generados por Vivado.

## 5. Arquitectura

El Processing System (PS) escribe la tabla del DAC y consulta los registros de medida por AXI4-Lite. En la lógica programable (PL), el controlador del DAC lee la RAM cíclicamente. El ADC captura las dos líneas de datos. El MAV acumula 65.536 códigos sin signo en 28 bits y entrega los 12 bits superiores de la suma. Cada bloque dura 65,536 ms. El frecuencímetro emplea histéresis alrededor de 2048, con umbrales de 1948 y 2148. El programa calcula la frecuencia dividiendo 1.000.000 entre el periodo en muestras y trata el valor cero como medida no disponible.

![Diagrama del sistema en IP Integrator](Documentacion/19_BLOCK_DESIGN_GENERAL.png)

## 6. Conexiones físicas

Direcciones vistas desde la FPGA. El [XDC](Hardware/Constraints/Zybo-Z7-10-Master.xdc) usa LVCMOS33.

| Módulo | Puerto | Señal | Dirección | Pin |
|---|---|---|---|---|
| DA2 | JD | DAC_nSYNC | Salida | T14 |
| DA2 | JD | DAC_D1 | Salida | T15 |
| DA2 | JD | DAC_CLK_OUT | Salida | R14 |
| AD1 | JE | ADC_CS | Salida | V12 |
| AD1 | JE | ADC_D0 | Entrada | W16 |
| AD1 | JE | ADC_D1 | Entrada | J15 |
| AD1 | JE | ADC_SCLK | Salida | H15 |

## 7. Relojes y temporización

| Rama | Reloj de lógica | Reloj serie | Cadencia |
|---|---:|---:|---:|
| ADC | 200 MHz | 20 MHz | 1 µs por muestra, 1 MSPS |
| DAC | 100 MHz | 10 MHz | 1,8 µs por actualización |

El ADC recibe 16 flancos de bajada por trama. El pulso DRDY dura 5 ns. En el DAC, una tabla de N muestras genera una frecuencia aproximada de 1 / (N × 1,8 µs).

## 8. Parte básica

El [programa básico](Software/Parte_Basica/helloworld.c) escribe 16.384 posiciones con el índice módulo 4096. Se repiten cuatro rampas de 12 bits. Se leen el MAV y el periodo y se muestran por UART.

## 9. Parte avanzada

El [programa avanzado](Software/Parte_Avanzada/helloworld.c) recalcula la tabla al recibir un comando. En Termite se envía un carácter por operación.

| Tecla | Acción |
|---|---|
| 1 | Diente de sierra |
| 2 | Triangular |
| 3 | Cuadrada |
| 4 | Sinusoidal |
| + | Aumenta la amplitud hasta el nivel 16 |
| - | Reduce la amplitud hasta el nivel 1 |
| f | Recorre 4096, 2048, 1024 y 512 muestras y vuelve a 4096 |

## 10. Organización

- Hardware/AXI_IP contiene las dos IP con sus fuentes, controladores, metadatos y drivers. El MAV y el frecuencímetro están en ADC_AXI_1.0/src.
- Hardware/Block_Design, Hardware/Constraints y Hardware/Scripts contienen el diseño, los pines y los scripts Tcl.
- Software contiene las dos aplicaciones independientes, cada una con su script de enlace.
- Simulaciones agrupa los bancos por convertidor. Exportacion incluye un BIT y su XSA. Documentacion reúne las capturas.

## 11. Reconstrucción en Vivado

1. Abrir Vivado 2019.2. En la consola Tcl, cambiar con cd a la raíz del repositorio. La carpeta build debe estar libre.
2. Ejecutar `source Hardware/Scripts/reconstruir.tcl`. El script crea el proyecto, registra las IP locales, importa el BD, lee el XDC, valida el diseño y genera el wrapper y los productos de las IP.
3. Abrir el diseño elaborado y comprobar que el nivel superior sea design_1_wrapper. Ejecutar Run Synthesis, Run Implementation y Generate Bitstream. Revisar los informes antes de exportar.
4. En File > Export > Export Hardware, incluir el bitstream. El archivo block_design.tcl es una exportación alternativa del BD para un proyecto vacío con las mismas IP registradas. Usar una sola de las dos vías.

## 12. Configuración de Vitis

1. Crear un workspace vacío. En File > New > Platform Project elegir el XSA de Exportacion, procesador ps7_cortexa9_0 y dominio standalone. Generar la plataforma y el BSP.
2. Crear dos Application Projects de tipo Empty Application (C) sobre esa plataforma. Importar en cada src los archivos de su carpeta Software, incluido lscript.ld. Cada aplicación tiene su propio main.
3. Comprobar que xparameters.h incluye las dos IP. Añadir la biblioteca matemática m al enlazador de la avanzada y compilar cada aplicación. Los drivers empaquetados están en las carpetas drivers de cada IP.

## 13. Programación y ejecución

Conectar los módulos con la placa apagada. Para medir la señal generada, unir salida y entrada analógicas con masa común. Seleccionar JTAG y conectar el USB. En Vitis usar Program FPGA con el BIT de Exportacion y ejecutar el ELF elegido en el Cortex-A9. Abrir el puerto serie de la placa en Termite a 115200 bit/s, 8 bits, sin paridad, un bit de parada y sin control de flujo. UART1 utiliza MIO 48 y 49.

## 14. Simulaciones

En un proyecto de simulación para el mismo dispositivo añadir los VHDL de src de una IP y los bancos correspondientes como Simulation Sources. Seleccionar VHDL 2008 y el banco como Simulation Top. Ejecutar Run Behavioral Simulation. Usar proyectos separados para ADC y DAC.

- ADC. tb_FSM_ADC muestra los estados de control. tb_cadencia comprueba el periodo, la trama y DRDY. En tb_MAV dejar transcurrir al menos 65,536 ms por bloque. tb_Frecuenciometro_ADC permite observar el cruce de los umbrales y el periodo.
- DAC. Prescaler_TB comprueba la división del reloj, Shift_Register_TB la salida serie y FSM_secuencia_TB la secuencia de control. MemRAM_TB y AddrCtrl_TB ejercitan la memoria y sus direcciones. DAC_Controller_TB e Integracion_sin_Axi_TB reúnen los bloques para observar las tramas y la actualización.

![Trama del ADC](Documentacion/02_ADC_TRAMA.png)
![Trama del DAC](Documentacion/05_DAC_TRAMA.png)
![Alternancia en el MAV](Documentacion/12_MAV_ALTERNANCIA.png)
![Histéresis del frecuencímetro](Documentacion/17_FRECUENCIMETRO_HISTERESIS.png)

## 15. Resultados experimentales

Para 4096 muestras se registraron periodos próximos a 7373 muestras del ADC y lecturas de 135 Hz. Al reducir la longitud de la tabla se observaron lecturas de 542 Hz y de 1084–1085 Hz. La resolución de un periodo en muestras y la división entera limitan la precisión. Las capturas de laboratorio documentan el comportamiento observado durante el desarrollo. La revisión final del MAV se comprobó en simulación.

![Cambio de frecuencia en Termite](Documentacion/08_Avanzada_Frecuencia.png)

## 16. Consumo de recursos

Resultados de impl_mav65536.

| LUT | FF | BRAM | DSP |
|---:|---:|---:|---:|
| 776 | 1367 | 6 | 0 |

![Utilización](Documentacion/24_UTILIZATION_SUMMARY.png)

## 17. Temporización, potencia y limitaciones

El informe de rutado da WNS de +0,641 ns y WHS de +0,014 ns en los caminos analizados. La potencia estimada es 1,539 W. Los 34 avisos TIMING-17 señalan elementos secuenciales sin reloj reconocido. Los 20 avisos REQP-1839 afectan al control asíncrono de RAMB36. Queda por revisar la cobertura del reloj dividido y la liberación del reset de memoria. Durante la elaboración RTL también aparecen avisos de desfase DDR y restricciones internas de IP sin celda coincidente.

![Temporización](Documentacion/26_TIMING_SUMMARY.png)
![Potencia](Documentacion/30_POWER_SUMMARY.png)

## 18. Documentación

La [memoria de la práctica](Memoria_DCSE_Daniel_Delgado.pdf) incluye el diagrama de conexiones, las simulaciones, las medidas de laboratorio y los resultados de implementación. El BIT y el XSA proceden de la exportación de la revisión 9 con MAV de 65.536 muestras. Ambas aplicaciones usan la misma configuración de la lógica programable.
