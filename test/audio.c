#include <math.h>
#include <stdint.h>
#include <stdio.h>

static void write_u16_le(FILE *f, uint16_t value) {
    fputc(value & 0xff, f);
    fputc((value >> 8) & 0xff, f);
}

static void write_u32_le(FILE *f, uint32_t value) {
    fputc(value & 0xff, f);
    fputc((value >> 8) & 0xff, f);
    fputc((value >> 16) & 0xff, f);
    fputc((value >> 24) & 0xff, f);
}

int main(void) {
    const uint32_t sample_rate = 44100;
    const uint16_t channels = 1;
    const uint16_t bits_per_sample = 16;
    const double duration_seconds = 2.0;
    const double frequency_hz = 440.0;
    const uint32_t sample_count = (uint32_t)(sample_rate * duration_seconds);
    const uint32_t data_size = sample_count * channels * (bits_per_sample / 8);

    FILE *f = fopen("audio.wav", "wb");
    if (!f) {
        perror("Failed to create audio.wav");
        return 1;
    }

    fwrite("RIFF", 1, 4, f);
    write_u32_le(f, 36 + data_size);
    fwrite("WAVE", 1, 4, f);
    fwrite("fmt ", 1, 4, f);
    write_u32_le(f, 16);
    write_u16_le(f, 1);                 // PCM
    write_u16_le(f, channels);
    write_u32_le(f, sample_rate);
    write_u32_le(f, sample_rate * channels * bits_per_sample / 8);
    write_u16_le(f, channels * bits_per_sample / 8);
    write_u16_le(f, bits_per_sample);
    fwrite("data", 1, 4, f);
    write_u32_le(f, data_size);

    for (uint32_t i = 0; i < sample_count; i++) {
        double t = (double)i / sample_rate;
        int16_t sample = (int16_t)(12000.0 * sin(2.0 * 3.141592653589793 * frequency_hz * t));
        write_u16_le(f, (uint16_t)sample);
    }

    fclose(f);
    puts("Successfully Created audio.wav");
    return 0;
}
