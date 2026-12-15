NVCC = nvcc
CFLAGS = -Iinclude
DEPS = include/vecadd.cuh include/helpers.cuh include/cgol.cuh
OBJ = src/main.o src/vecadd.o src/helpers.o src/cgol.o
TARGET = bin/main

target: $(TARGET)

$(TARGET): $(OBJ) | bin
	$(NVCC) -o $@ $^

bin:
	mkdir -p $@

%.o: %.cu $(DEPS)
	$(NVCC) -c -o $@ $< $(CFLAGS)

clean:
	rm -rf src/*.o $(TARGET)