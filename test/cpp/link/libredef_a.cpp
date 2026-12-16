// cicilang 1.6.156: a unit over <byteswap.h>, built in one command before libredef_b.cpp, which includes no such header
#include <byteswap.h>
#include <cstdio>
unsigned from_b(unsigned);
int main() { std::printf("%x %x\n", (unsigned)__bswap_32(0x01020304u), from_b(5)); return 0; }
