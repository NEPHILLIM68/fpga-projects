#include "xil_printf.h"
#include "ff.h"
#include <string.h>

#define LINE_BUF_SIZE 256

int read_line(FIL *file, char *line, int max_len)
{
    UINT br;
    char c;
    int idx = 0;
    FRESULT res;

    while (idx < max_len - 1) {
        res = f_read(file, &c, 1, &br);

        if (res != FR_OK || br == 0) {
            break;
        }

        if (c == '\n') {
            break;
        }

        if (c != '\r') {
            line[idx++] = c;
        }
    }

    line[idx] = '\0';

    if (idx == 0 && br == 0) {
        return 0;   // EOF
    }

    return 1;       // line read
}

int main()
{
    FATFS fatfs;
    FIL file;
    FRESULT res;
    char line[LINE_BUF_SIZE];
    char *index;
    char *challenge;
    char *response;
    int line_num = 0;

    xil_printf("CSV CRP print start\r\n");

    res = f_mount(&fatfs, "", 1);
    if (res != FR_OK) {
        xil_printf("SD mount failed. Error = %d\r\n", res);
        return -1;
    }

    xil_printf("SD mount successful\r\n");

    res = f_open(&file, "crps.csv", FA_READ);
    if (res != FR_OK) {
        xil_printf("File open failed. Error = %d\r\n", res);
        return -1;
    }

    xil_printf("CSV file opened successfully\r\n\r\n");

    while (read_line(&file, line, LINE_BUF_SIZE)) {
        line_num++;

        if (strlen(line) == 0) {
            continue;
        }

        if (line_num == 1) {
            xil_printf("Header: %s\r\n", line);
            continue;
        }

        // CSV assumed: Index,Challenge,Response
        index     = strtok(line, ",");
        challenge = strtok(NULL, ",");
        response  = strtok(NULL, ",");

        if (challenge != NULL && response != NULL) {
            xil_printf("CRP %d\r\n", line_num - 1);
            xil_printf("Index    : %s\r\n", index);
            xil_printf("Challenge: %s\r\n", challenge);
            xil_printf("Response : %s\r\n", response);
            xil_printf("--------------------\r\n");
        }
    }

    f_close(&file);

    xil_printf("\r\nCSV CRP print complete\r\n");

    return 0;
}