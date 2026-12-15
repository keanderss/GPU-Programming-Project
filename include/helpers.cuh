#ifndef HELPERS_CUH
#define HELPERS_CUH

void cudaCheck(cudaError_t err);
char *readFile(const char *filename, size_t *file_size);
typedef struct GameBoard {
    size_t width;
    size_t height;
    char *cells;
} GameBoard;
GameBoard validateGameBoard(char *inputData, size_t inputSize);

#endif