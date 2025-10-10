# CIS-11: Arrays & Iteration
# Hybrid C / C++ / Assembly project

CC       := gcc
CXX      := g++
ASM      := yasm

CFLAGS   := -c -Wall -gdwarf-2 -m64 -no-pie
CXXFLAGS := -c -Wall -gdwarf-2 -m64 -std=c++17 -no-pie
YASMFLAGS:= -f elf64 -g dwarf2 -Werror
LDFLAGS  := -Wall -gdwarf-2 -m64 -no-pie -z noexecstack

BIN_NAME := main
BIN      := ./$(BIN_NAME)
OBJS     := main.o manager.o display_array.o reverse.o

default: $(BIN)
.PHONY: default run clean

$(BIN): $(OBJS)
	$(CXX) $(LDFLAGS) -o $@ $^

main.o: main.c
	$(CC) $(CFLAGS) -o $@ $<

manager.o: manager.asm
	$(ASM) $(YASMFLAGS) -o $@ $<

display_array.o: display_array.asm
	$(ASM) $(YASMFLAGS) -o $@ $<

reverse.o: reverse.cpp
	$(CXX) $(CXXFLAGS) -o $@ $<

run: $(BIN)
	$(BIN)

clean:
	rm -f $(OBJS) $(BIN)
