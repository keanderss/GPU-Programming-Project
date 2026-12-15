#include <stdio.h>
#include <string.h>
#include <vecadd.cuh>
#include <cgol.cuh>

int main(int argc, char *argv[]) {
    char *program;
    
    if (argc > 1 && strncmp(argv[1], "--program=", 10) == 0) {
        program = argv[1] + 10;
        if (*program == '\0') {
            fprintf(stderr, "Error: No program argument defined\n");
            exit(EXIT_FAILURE);
        }
    } else {
        fprintf(stderr, "Error: No program argument defined\n");
        exit(EXIT_FAILURE);
    }

    // List of programs below

    if (strcmp(program, "vecadd") == 0) {
        vecAdd(argc, argv);
    }

    if (strcmp(program, "cgol") == 0) {
        cgol(argc, argv);
    }

    return EXIT_SUCCESS;
}