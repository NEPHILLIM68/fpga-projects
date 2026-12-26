/******************************************************************************
* Copyright (C) 2023 Advanced Micro Devices, Inc. All Rights Reserved.
* SPDX-License-Identifier: MIT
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

// #include <stdio.h>
// #include "platform.h"
// // #include "xil_printf.h"


// int main()
// {
//     init_platform();

//     printf("Hello World\n\r");
//     printf("Successfully ran Hello World application");

    
//     cleanup_platform();
//     return 0;
// }

#include "xgpio.h"
#include "xparameters.h"
#include "xil_printf.h"
#include "platform.h"
#include "sleep.h"

XGpio sw;
XGpio led;

int main()
{
    int sw_val;

    init_platform();

    xil_printf("Switch -> LED mapping started\r\n");

    // Initialize GPIO using LookupConfig (no DEVICE_ID needed)
    XGpio_Config *cfg;

    // GPIO 0 → switches
    cfg = XGpio_LookupConfig(1);
    XGpio_CfgInitialize(&sw, cfg, cfg->BaseAddress);

    // GPIO 1 → LEDs
    cfg = XGpio_LookupConfig(0);
    XGpio_CfgInitialize(&led, cfg, cfg->BaseAddress);

    // Set direction
    XGpio_SetDataDirection(&sw, 1, 0xFF);   // input (switches)
    XGpio_SetDataDirection(&led, 1, 0x00);  // output (LEDs)

    while(1)
    {
        // Read switches
        sw_val = XGpio_DiscreteRead(&sw, 1);

        // Write to LEDs
        XGpio_DiscreteWrite(&led, 1, sw_val);

        // Optional debug print
        xil_printf("SW: %d\r\n", sw_val);

        usleep(100000); // 100ms delay
    }

    cleanup_platform();
    return 0;
}