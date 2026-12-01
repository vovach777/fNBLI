# Linux build (clang++ by default; `make CXX=g++` also works).
#   make            -> build/fNBLI and build/NBLI, tuned for this CPU (-march=native)
#   make ARCH=-mavx2  portable AVX2 build (fNBLI needs AVX2 at least)
#   make STATIC=1   static binaries
# imageio *.c are compiled as C++ (like upstream: g++ ... src/imageio/*.c), so only CXX matters.
ifeq ($(origin CXX),default)
CXX = clang++
endif
ARCH   ?= -march=native
OPT    ?= -O3
CXXFLAGS = $(OPT) $(ARCH) -Wall -std=c++17
LDFLAGS  = $(if $(STATIC),-static,)

IMAGEIO_SRC = $(wildcard src/imageio/*.c) src/imageio/uPNG/uPNG.c
IMAGEIO_OBJ = $(patsubst src/%.c,build/%.o,$(IMAGEIO_SRC))

all: build/fNBLI build/NBLI

build/%.o: src/%.c
	@mkdir -p $(dir $@)
	$(CXX) $(CXXFLAGS) -x c++ -c $< -o $@

build/fNBLI: src/fNBLI/main.cpp src/fNBLI/fNBLI.cpp $(wildcard src/fNBLI/*.h) $(IMAGEIO_OBJ)
	$(CXX) $(CXXFLAGS) src/fNBLI/main.cpp src/fNBLI/fNBLI.cpp $(IMAGEIO_OBJ) $(LDFLAGS) -o $@

build/NBLI: src/NBLI/main.cpp src/NBLI/NBLI.cpp $(wildcard src/NBLI/*.h) $(IMAGEIO_OBJ)
	$(CXX) $(CXXFLAGS) src/NBLI/main.cpp src/NBLI/NBLI.cpp $(IMAGEIO_OBJ) $(LDFLAGS) -o $@

clean:
	rm -rf build

.PHONY: all clean
