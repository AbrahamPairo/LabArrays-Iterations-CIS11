CC      = gcc
CXX     = g++
ASM     = yasm

CFLAGS   = -Wall -gdwarf-2 -m64 -no-pie
ASMFLAGS = -f elf64 -g dwarf2 -Werror
CPPFLAGS = -Wall -gdwarf-2 -m64 -std=c++17 -no-pie -Werror
LDFLAGS  = -Wall -gdwarf-2 -m64 -Werror -no-pie -z noexecstack -L. -lPuhfessorP

OBJS = main.o manager.o display_array.o reverse.o

.PHONY: build clean run

build: $(OBJS)
	$(CXX) $(LDFLAGS) -o main $(OBJS)

main.o: main.c
	$(CC) $(CFLAGS) -c main.c -o main.o

manager.o: manager.asm
	$(ASM) $(ASMFLAGS) manager.asm -o manager.o

display_array.o: display_array.asm
	$(ASM) $(ASMFLAGS) display_array.asm -o display_array.o

reverse.o: reverse.cpp
	$(CXX) $(CPPFLAGS) -c reverse.cpp -o reverse.o

run: build
	./main

clean:
	rm -f *.o main

