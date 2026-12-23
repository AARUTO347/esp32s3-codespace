#include <stdio.h>
#include "freertos/FreeRTOS.h"
#include "freertos/task.h"
#include "esp_chip_info.h"
#include "esp_psram.h"
#include "esp_system.h"

void app_main(void)
{
    esp_chip_info_t info;
    esp_chip_info(&info);

    printf("Hello from GitHub Codespaces + ESP-IDF (ESP32-S3-N16R8)!\n");
    printf("Chip: %d cores, revision %d\n", info.cores, info.revision);
    printf("PSRAM: %s (%lu bytes)\n",
           esp_psram_is_initialized() ? "OK" : "NOT DETECTED",
           (unsigned long)esp_psram_get_size());
    printf("Free heap: %lu bytes\n", (unsigned long)esp_get_free_heap_size());

    for (int i = 0; ; i++) {
        printf("Tick %d\n", i);
        vTaskDelay(pdMS_TO_TICKS(1000));
    }
}
