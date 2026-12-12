#include <stdio.h>
#include <helpers.cuh>

__global__ void vecAdd_kernel(float *V1_d, float *V2_d, float *V3_d, int size) {
    int idx = blockIdx.x*blockDim.x + threadIdx.x;
    if (idx > size) return;
    V3_d[idx] = V1_d[idx] + V2_d[idx];
}

int vecAdd(int argc, char *argv[]) {
    int size;
    size_t V1_size, V2_size, V3_size;
    float *V1_h, *V2_h, *V3_h;
    float *V1_d, *V2_d, *V3_d;

    if (argc > 2 && strncmp(argv[2], "--vec-sz=", 9) == 0) {
        size = atoi(argv[2] + 9);
        if (size <= 0) {
            fprintf(stderr, "Error: Invalid vector size\n");
            exit(EXIT_FAILURE);
        }
    } else {
        size = 1000;
    }

    V1_size = (size_t) size*sizeof(float);
    V2_size = (size_t) size*sizeof(float);
    V3_size = (size_t) size*sizeof(float);

    V1_h = (float*)malloc(V1_size);
    V2_h = (float*)malloc(V2_size);
    V3_h = (float*)malloc(V3_size);

    // Ensure that memory was successfully allocated by
    // checking that malloc did not return NULL
    if (V1_h == NULL || V2_h == NULL || V3_h == NULL) {
        fprintf(stderr, "Error: Failed to allocate memory\n");
        exit(EXIT_FAILURE);  
    }

    for (int i = 0; i < size; i++) {
        V1_h[i] = (float)rand();
        V2_h[i] = (float)rand();
    }

    cudaCheck(cudaMalloc((void**)&V1_d, V1_size));
    cudaCheck(cudaMalloc((void**)&V2_d, V2_size));
    cudaCheck(cudaMalloc((void**)&V3_d, V3_size));

    cudaCheck(cudaMemcpy(V1_d, V1_h, V1_size, cudaMemcpyHostToDevice));
    cudaCheck(cudaMemcpy(V2_d, V2_h, V2_size, cudaMemcpyHostToDevice));

    int block_size = 128;
    int block_count = (size + block_size - 1) / block_size;

    vecAdd_kernel<<<block_count, block_size>>>(V1_d, V2_d, V3_d, size);

    cudaCheck(cudaDeviceSynchronize());

    cudaCheck(cudaMemcpy(V3_h, V3_d, V3_size, cudaMemcpyDeviceToHost));

    for (int i = 0; i < size; i++) {
        printf("%.f \t+ \t%.f \t= %.f\n", V1_h[i], V2_h[i], V3_h[i]);
    }

    // Free memory and prevent dangling pointers
    cudaCheck(cudaFree(V1_d));
    V1_d = NULL;
    cudaCheck(cudaFree(V2_d));
    V2_d = NULL;
    cudaCheck(cudaFree(V3_d));
    V3_d = NULL;

    free(V1_h);
    V1_h = NULL;
    free(V2_h);
    V2_h = NULL;
    free(V3_h);
    V3_h = NULL;
    
    return EXIT_SUCCESS;
}