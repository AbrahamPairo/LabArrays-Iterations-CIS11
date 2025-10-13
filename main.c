#include <stdio.h>

extern long manager(void);

int main(void) {
    printf("Welcome to Arrays of Integers\n");
    printf("Brought to you by Abraham Pairo\n\n");

    long the_mean = manager();

    printf("\nMain received this number: %ld\n", the_mean);
    printf("Main will return 0 to the operating system. Bye!\n");
    return 0;
}

