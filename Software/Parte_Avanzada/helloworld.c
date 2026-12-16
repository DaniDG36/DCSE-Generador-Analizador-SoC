/******************************************************************************
*
* Copyright (C) 2009 - 2014 Xilinx, Inc.  All rights reserved.
*
* Permission is hereby granted, free of charge, to any person obtaining a copy
* of this software and associated documentation files (the "Software"), to deal
* in the Software without restriction, including without limitation the rights
* to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
* copies of the Software, and to permit persons to whom the Software is
* furnished to do so, subject to the following conditions:
*
* The above copyright notice and this permission notice shall be included in
* all copies or substantial portions of the Software.
*
* Use of the Software is limited solely to applications:
* (a) running on a Xilinx device, or
* (b) that interact with a Xilinx device through a bus or interconnect.
*
* THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
* IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
* FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL
* XILINX  BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER LIABILITY,
* WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM, OUT OF
* OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
* SOFTWARE.
*
* Except as contained in this notice, the name of the Xilinx shall not be used
* in advertising or otherwise to promote the sale, use or other dealings in
* this Software without prior written authorization from Xilinx.
*
******************************************************************************/

/*
 * helloworld.c: simple test application
 *
 * This application configures UART 16550 to baud rate 9600.
 * PS7 UART (Zynq) is not initialized by this application, since
 * bootrom/bsp configures it to baud rate 115200
 *
 * ------------------------------------------------
 * | UART TYPE   BAUD RATE                        |
 * ------------------------------------------------
 *   uartns550   9600
 *   uartlite    Configurable only in HW design
 *   ps7_uart    115200 (configured by bootrom/bsp)
 */


#include "xparameters.h"
#include "xil_printf.h"
#include "sleep.h"
#include "xuartps_hw.h"
#include "dac_axilite.h"
#include "adc_axi.h"
#include <math.h>

// Direcciones de las IP
#define DAC_BASE XPAR_DAC_AXILITE_0_S00_AXI_BASEADDR
#define ADC_BASE XPAR_ADC_AXI_0_S00_AXI_BASEADDR

// Registros DAC
#define WR_ENA    DAC_AXILITE_S00_AXI_SLV_REG0_OFFSET
#define DATA_IN   DAC_AXILITE_S00_AXI_SLV_REG1_OFFSET
#define ADDR_WR   DAC_AXILITE_S00_AXI_SLV_REG2_OFFSET
#define START_DAC DAC_AXILITE_S00_AXI_SLV_REG3_OFFSET

// Registros ADC
#define START_ADC ADC_AXI_S00_AXI_SLV_REG0_OFFSET
#define MAV       ADC_AXI_S00_AXI_SLV_REG1_OFFSET
#define PERIODO   ADC_AXI_S00_AXI_SLV_REG2_OFFSET

// Puntos que tiene la senoidal
#define PUNTOS_SENO 256

int seno[PUNTOS_SENO];

// Generamos los valores de la senoidal
void generarSeno()
{
    int i;
    double angulo;
    double PI = 3.14159265;

    // Calculamos los puntos de un periodo completo
    for (i=0; i<PUNTOS_SENO; i++)
    {
        angulo = 2.0 * PI * i / PUNTOS_SENO;
        seno[i] = (int)(2047.0 * sin(angulo));
    }
}

// Cargamos los valores en la memoria del DAC
void cargarDAC(int forma, int amplitud, int muestras)
{
    int i, pos, valor, dato;

    for (i=0; i<16384; i++)
    {
        // Posicion dentro del periodo
        pos = i % muestras;

        // Diente de sierra
        if (forma == 1)
        {
            valor = -2047 + 4094 * pos / (muestras-1);
        }

        // Triangular
        if (forma == 2)
        {
            if (pos < muestras/2)
            {
                valor = -2047 + 4094 * pos / (muestras/2);
            }
            else
            {
                valor = 2047 - 4094 * (pos-muestras/2) / (muestras/2);
            }
        }

        // Cuadrada
        if (forma == 3)
        {
            if (pos < muestras/2)
            {
                valor = 2047;
            }
            else
            {
                valor = -2047;
            }
        }

        // Senoidal
        if (forma == 4)
        {
            // Cogemos el valor de la tabla
            valor = seno[pos * PUNTOS_SENO / muestras];
        }

        // Ajustamos la amplitud y sumamos 2048 para tener valores positivos
        dato = 2048 + valor * amplitud / 16;

        // Escribimos en la memoria
        DAC_AXILITE_mWriteReg(DAC_BASE, ADDR_WR, i);
        DAC_AXILITE_mWriteReg(DAC_BASE, DATA_IN, dato);

        DAC_AXILITE_mWriteReg(DAC_BASE, WR_ENA, 1);
        DAC_AXILITE_mWriteReg(DAC_BASE, WR_ENA, 0);
    }
}

int main(void)
{
    int forma = 1;
    int amplitud = 16;
    int muestras=4096;
    int cambiar;
    char tecla;

    u32 mav, periodo, frecuencia;

    // Preparamos el ADC y el DAC
    ADC_AXI_mWriteReg(ADC_BASE, START_ADC, 0);

    DAC_AXILITE_mWriteReg(DAC_BASE, WR_ENA, 0);
    DAC_AXILITE_mWriteReg(DAC_BASE, START_DAC, 0);

    // Generamos la tabla de la senoidal
    generarSeno();

    // Empezamos con el diente de sierra
    cargarDAC(forma, amplitud, muestras);

    // Arrancamos el DAC
    DAC_AXILITE_mWriteReg(DAC_BASE, START_DAC, 1);
    usleep(10);
    DAC_AXILITE_mWriteReg(DAC_BASE, START_DAC, 0);

    // Arrancamos el ADC
    usleep(1000);
    ADC_AXI_mWriteReg(ADC_BASE, START_ADC, 1);

    // Menu para controlar el generador desde Termite
    xil_printf("GENERADOR DE FUNCIONES\r\n");
    xil_printf("1: Diente de sierra\r\n");
    xil_printf("2: Triangular\r\n");
    xil_printf("3: Cuadrada\r\n");
    xil_printf("4: Senoidal\r\n");
    xil_printf("+: Subir amplitud\r\n");
    xil_printf("-: Bajar amplitud\r\n");
    xil_printf("f: Cambiar frecuencia\r\n\r\n");

    while (1)
    {
        cambiar = 0;

        // Miramos si se ha pulsado alguna tecla
        if (XUartPs_IsReceiveData(STDIN_BASEADDRESS))
        {
            tecla = (char)XUartPs_RecvByte(STDIN_BASEADDRESS);

            if (tecla == '1')
            {
                forma = 1;
                cambiar = 1;
            }

            if (tecla == '2')
            {
                forma = 2;
                cambiar = 1;
            }

            if (tecla == '3')
            {
                forma = 3;
                cambiar = 1;
            }

            if (tecla == '4')
            {
                forma = 4;
                cambiar = 1;
            }

            // Subimos la amplitud hasta el maximo
            if (tecla == '+')
            {
                if (amplitud < 16)
                {
                    amplitud++;
                    cambiar = 1;
                }
            }

            // Bajamos la amplitud
            if (tecla == '-')
            {
                if (amplitud > 1)
                {
                    amplitud--;
                    cambiar = 1;
                }
            }

            // Cambiamos la frecuencia reduciendo las muestras
            if (tecla == 'f')
            {
                muestras = muestras/2;

                // Cuando llega al minimo vuelve al principio
                if (muestras < 512)
                {
                    muestras = 4096;
                }

                cambiar = 1;
            }
        }

        // Actualizamos la señal si se ha cambiado algo
        if (cambiar == 1)
        {
            cargarDAC(forma, amplitud, muestras);

            xil_printf("Forma = %d | Amplitud = %d | Muestras = %d\r\n",
                       forma, amplitud, muestras);
        }

        // Leemos los datos del ADC
        mav = ADC_AXI_mReadReg(ADC_BASE, MAV);
        periodo = ADC_AXI_mReadReg(ADC_BASE, PERIODO);

        mav = mav & 0x0FFF;

        // Calculamos la frecuencia en Hz
        if (periodo != 0)
        {
            frecuencia = 1000000U / periodo;

            xil_printf("MAV = %u | PERIODO = %u | FRECUENCIA = %u Hz\r\n",
                       mav, periodo, frecuencia);
        }
        else
        {
            xil_printf("MAV = %u | FRECUENCIA NO DISPONIBLE\r\n", mav);
        }

        // Esperamos medio segundo
        usleep(500000);
    }

    return 0;
}
