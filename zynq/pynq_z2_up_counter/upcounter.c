#include "xparameters.h"
#include "xgpio.h"
#include "xil_printf.h"
#include "xstatus.h"

#define BTN_CHANNEL 1
#define LED_CHANNEL 2

#define BTN0_MASK 0x1

int main()
{
    XGpio gpio0;
    int status;
    u32 btn_value;
    u32 counter = 0;

    xil_printf("4-bit up-counter with BTN0 reset start\r\n");

    status = XGpio_Initialize(&gpio0, XPAR_XGPIO_0_BASEADDR);
    if (status != XST_SUCCESS) {
        xil_printf("GPIO initialization failed\r\n");
        return XST_FAILURE;
    }

    // Channel 1 = buttons input
    XGpio_SetDataDirection(&gpio0, BTN_CHANNEL, 0xF);

    // Channel 2 = LEDs output
    XGpio_SetDataDirection(&gpio0, LED_CHANNEL, 0x0);

    while (1) {
        btn_value = XGpio_DiscreteRead(&gpio0, BTN_CHANNEL);

        if (btn_value & BTN0_MASK) {
            counter = 0;
            xil_printf("Reset pressed. Counter = 0\r\n");

            // wait until BTN0 is released
            while (XGpio_DiscreteRead(&gpio0, BTN_CHANNEL) & BTN0_MASK);
        } else {
            counter = (counter + 1) & 0xF;
            xil_printf("Counter = %lu\r\n", counter);
        }

        XGpio_DiscreteWrite(&gpio0, LED_CHANNEL, counter);

        // delay
        for (volatile int i = 0; i < 20000000; i++);
    }

    return 0;
}