__global__ void kernel(float *V1_d, float *V2_d, float *V3_d, int size) {
    int idx = blockIdx.x*blockDim.x + threadIdx.x;
    if (idx > size) return;
    V3_d[idx] = V1_d[idx] + V2_d[idx];
}