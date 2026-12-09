main: main.cu kernel.cu
	nvcc main.cu -o $@