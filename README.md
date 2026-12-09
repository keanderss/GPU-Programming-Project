# GPU Programming Project

For now, this repo contains a basic CUDA Vector Add application.

## Requirements
 - A CUDA Compatible GPU
 - NVCC and CUDA Toolkit [[Link](https://developer.nvidia.com/cuda-toolkit-archive)]

## Basic usage with make

Build with make:

```sh
make
```

Run the binary:

```sh
./main
```

Custom vector size:

```sh
./main --vec-sz=10
```