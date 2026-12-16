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
#include "xil_io.h"
#include "xil_printf.h"
#include "sleep.h"
#include "dac_axilite.h"
#include "adc_axi.h"

// Direcciones base
#define DAC_BASE XPAR_DAC_AXILITE_0_S00_AXI_BASEADDR
#define ADC_BASE XPAR_ADC_AXI_0_S00_AXI_BASEADDR

// Registros DAC
#define WR_ENA   DAC_AXILITE_S00_AXI_SLV_REG0_OFFSET
#define DATA_IN  DAC_AXILITE_S00_AXI_SLV_REG1_OFFSET
#define ADDR_WR  DAC_AXILITE_S00_AXI_SLV_REG2_OFFSET
#define START_DAC DAC_AXILITE_S00_AXI_SLV_REG3_OFFSET

// Registros ADC
#define START_ADC ADC_AXI_S00_AXI_SLV_REG0_OFFSET
#define MAV       ADC_AXI_S00_AXI_SLV_REG1_OFFSET
#define PERIODO   ADC_AXI_S00_AXI_SLV_REG2_OFFSET

// Frecuencia de muestreo del ADC
#define ADC_SAMPLE_RATE 1000000U

int main(void)
{
    u32 i;
    u32 dato_mav;
    u32 periodo;
    u32 frecuencia_mHz;

    // Inicializacion
    ADC_AXI_mWriteReg(ADC_BASE, START_ADC, 0);

    DAC_AXILITE_mWriteReg(DAC_BASE, WR_ENA, 0);
    DAC_AXILITE_mWriteReg(DAC_BASE, START_DAC, 0);

    // Carga del diente de sierra en la memoria del DAC
    for (i = 0; i < 16384; i++)
    {
        DAC_AXILITE_mWriteReg(DAC_BASE, ADDR_WR, i);
        DAC_AXILITE_mWriteReg(DAC_BASE, DATA_IN, i % 4096);

        DAC_AXILITE_mWriteReg(DAC_BASE, WR_ENA, 1);
        DAC_AXILITE_mWriteReg(DAC_BASE, WR_ENA, 0);
    }

    xil_printf("Memoria DAC cargada\r\n");

    // Inicio del DAC
    DAC_AXILITE_mWriteReg(DAC_BASE, START_DAC, 1);
    usleep(10);
    DAC_AXILITE_mWriteReg(DAC_BASE, START_DAC, 0);

    usleep(1000);

    // Inicio de la adquisicion ADC
    ADC_AXI_mWriteReg(ADC_BASE, START_ADC, 1);

    xil_printf("ADC iniciado\r\n\r\n");

    // Lectura de MAV y frecuencia
    while (1)
    {
        dato_mav = ADC_AXI_mReadReg(ADC_BASE, MAV) & 0x0FFF;
        periodo = ADC_AXI_mReadReg(ADC_BASE, PERIODO);

        if (periodo != 0)
        {
            frecuencia_mHz = (ADC_SAMPLE_RATE * 1000U) / periodo;

            xil_printf("MAV = %u | PERIODO = %u | FRECUENCIA = %u Hz\n",
                       dato_mav,
                       periodo,
                       frecuencia_mHz / 1000);
        }
        else
        {
            xil_printf("MAV = %u | PERIODO = 0 | FRECUENCIA NO DISPONIBLE\r\n",
                       dato_mav);
        }

        usleep(500000);
    }
}


