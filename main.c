#include <stdio.h>
#include <stdlib.h>

extern long manager(void);

int main(void) {
    printf("Welcome to Arrays of Integers\n");
    printf("Brought to you by Abraham Pairo\n\n");

    long mean = manager();

    printf("\nMain received this number: %ld\n", mean);
    printf("Main will return 0 to the operating system. Bye!\n");
    return 0;
}
