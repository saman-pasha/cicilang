#include <cstdio>
long l = 0x4142; unsigned char raw[8]; struct H { short a, b; } h = {1, 2};
char &ch = reinterpret_cast<char &>(l);
unsigned &u = reinterpret_cast<unsigned &>(raw);
int &w = (int &)h;
const unsigned char (&bytes)[8] = reinterpret_cast<const unsigned char (&)[8]>(l);
H &hh = reinterpret_cast<H &>(raw[4]);
int main() { ch++; u = 0x01020304u; hh.b = 9; printf("%lx %d %d %x %d %d\n", l, raw[0], raw[3], w, bytes[1], raw[6]); }
