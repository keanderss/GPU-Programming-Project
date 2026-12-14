#include <stdio.h>
#include <helpers.cuh>

void cudaCheck(cudaError_t err) {
    if (err != cudaSuccess) {
        fprintf(stderr, "CUDA Error: %s\n", cudaGetErrorString(err));
        exit(EXIT_FAILURE);
    }
}

char *readFile(const char *filename, size_t *file_size) {
    FILE *fp = fopen(filename, "r");
    size_t buffer_size = 1024;
    size_t size = 0;
    char line[buffer_size];
    char *data = NULL;

    if (fp == NULL) {
        fprintf(stderr, "readFile: Error opening file '%s'\n", filename);
        exit(EXIT_FAILURE);
    }

    while (fgets(line, sizeof(line), fp)) {
        size_t newline_size = strlen(line);
        char *temp = (char*)realloc(data, size + newline_size + 1);
        if (temp == NULL) {
            fprintf(stderr, "readFile: Memory allocation failed\n");
            free(data);
            fclose(fp);
            exit(EXIT_FAILURE);
        }
        data = temp;
        memcpy(data + size, line, newline_size);
        size += newline_size;
    }

    if (data == NULL) {
        fprintf(stderr, "readFile: File '%s' appears to be empty\n", filename);
        exit(EXIT_FAILURE);
    }

    fclose(fp);
    *file_size = size;
    return data;
}

GameBoard validateGameBoard(char *inputData, size_t inputSize) {

}