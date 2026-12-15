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
    GameBoard board;
    board.width = 0;
    board.height = 0;
    board.cells = NULL;

    size_t currentWidth = 0;
    for (int i = 0; i < inputSize; i++) {
        if ((board.width != 0 && currentWidth > board.width) || (currentWidth < board.width && inputData[i] == '\n')) {
            fprintf(stderr, "validateGameBoard: Badly formatted input\n");
            free(board.cells);
            exit(EXIT_FAILURE);
        }

        if (inputData[i] == '\n') {
            if (board.width == 0) board.width = currentWidth;
            board.height += 1;
            currentWidth = 0;
            continue;
        }

        if (inputSize - ((board.width + 1)*board.height) > board.width && currentWidth == 0) {
            char *temp = (char*)realloc(board.cells, board.width*board.height);
            if (temp == NULL) {
                fprintf(stderr, "validateGameBoard: Memory allocation failed\n");
                free(board.cells);
                exit(EXIT_FAILURE);
            }
            board.cells = temp;
        }
        
        board.cells[i - board.height] = inputData[i];
        currentWidth++;
    }

    return board;
}