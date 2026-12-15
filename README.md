# GPU Programming Project

For now, this repo contains a basic CUDA Vector Add application.

## Requirements
 - A CUDA Compatible GPU
 - NVCC and CUDA Toolkit [[Link](https://developer.nvidia.com/cuda-toolkit-archive)]
 - Make

## Basic usage

Build with make and run the binary with the basic vecadd program:

```sh
./run.sh --program=vecadd
```

Custom vector size:

```sh
./run.sh --program=vecadd --vec-sz=10
```

Game of life example:
```sh
./run.sh --program=cgol --input=input/still/block.txt
```