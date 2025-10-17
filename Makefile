CC      = gcc
CXX     = g++
ASM     = yasm

CFLAGS   = -Wall -gdwarf-2 -m64 -no-pie
ASMFLAGS = -f elf64 -g dwarf2 -Werror
CPPFLAGS = -Wall -gdwarf-2 -m64 -std=c++17 -no-pie -Werror
# Note the -L. -lPuhfessorP and the rpath to the binary's folder
LDFLAGS  = -Wall -gdwarf-2 -m64 -Werror -no-pie -z noexecstack -L. -lPuhfessorP -Wl,-rpath,'$$ORIGIN'

OBJS = main.o manager.o display_array.o reverse.o

.PHONY: build clean run

build: $(OBJS)
	$(CXX) $(LDFLAGS) -o main $(OBJS)

main.o: main.c
	$(CC) $(CFLAGS) -c $< -o $@

manager.o: manager.asm
	$(ASM) $(ASMFLAGS) $< -o $@

display_array.o: display_array.asm
	$(ASM) $(ASMFLAGS) $< -o $@

reverse.o: reverse.cpp
	$(CXX) $(CPPFLAGS) -c $< -o $@

clean:
	rm -f *.o main

run: build
	./main

