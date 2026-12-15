#include <stdio.h>
#include <helpers.cuh>

__global__ void cgolConvolutionKernel() {

}

int cgol(int argc, char *argv[]) {
    size_t file_size;
    char *filepath;
    
    if (argc > 2 && strncmp(argv[2], "--input=", 8) == 0) {
        filepath = argv[2] + 8;
        if (filepath[0] == 0) {
           fprintf(stderr, "Error: No filepath provided\n");
           exit(EXIT_FAILURE);
        }
    }

    char *fileData = readFile(filepath, &file_size);
    GameBoard board = validateGameBoard(fileData, file_size);
    
    char *curr_device;
    char *next_device;
    char *result_host = (char*)malloc(board.height*board.width);
    
    if (result_host == NULL) {
        fprintf(stderr, "Error: Memory allocation failed\n");
        free(board.cells);
        exit(EXIT_FAILURE);
    }

    printf("Board width: %zu\n", board.width);
    printf("Board height: %zu\n", board.height);

    printf("\n----- Input -----\n");

    for (int i = 0; i < board.height; i++) {
        for (int j = 0; j < board.width; j++) {
            printf("%c", board.cells[i * board.width + j]);
        }
        printf("\n");
    }

    cudaCheck(cudaMalloc((void**)&curr_device, board.height*board.width));
    cudaCheck(cudaMalloc((void**)&next_device, board.height*board.width));
    
    cudaCheck(cudaMemcpy(curr_device, board.cells, board.height*board.width, cudaMemcpyHostToDevice));

    const uint BLOCK_SIZE = 32;
    dim3 threadsPerBlock(BLOCK_SIZE, BLOCK_SIZE);
    const uint xBlocks = (board.width + BLOCK_SIZE - 1) / BLOCK_SIZE;
    const uint yBlocks = (board.height + BLOCK_SIZE - 1) / BLOCK_SIZE;
    dim3 numBlocks(xBlocks, yBlocks);

    // start of game loop

    cgolConvolutionKernel<<<numBlocks, threadsPerBlock>>>();

    cudaCheck(cudaDeviceSynchronize());

    cudaCheck(cudaMemcpy(result_host, next_device, board.height*board.width, cudaMemcpyDeviceToHost));

    // write to outfile
    // Calculate checksum
    // Loop detection

    // Swap the memory pointers to avoid uncessesary copying and memory allocation
    char *temp = curr_device;
    curr_device = next_device;
    next_device = temp;

    // end of game loop

    printf("\n----- Result -----\n");
    for (int i = 0; i < board.height; i++) {
        for (int j = 0; j < board.width; j++) {
            printf("%c", result_host[i * board.width + j]);
        }
        printf("\n");
    }

    free(board.cells);
    board.cells = NULL;
    free(result_host);
    board.cells = NULL;

    cudaCheck(cudaFree(curr_device));
    curr_device = NULL;
    cudaCheck(cudaFree(next_device));
    next_device = NULL;

    return EXIT_FAILURE;
}