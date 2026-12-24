#include <unistd.h>
#include <stdlib.h>
#include <stdio.h>
#include <string.h>
struct Foo { int v; };
int close(Foo &f) { return f.v; }
int abs(Foo f) { return f.v; }
int puts(int n) { return n; }
namespace q { int strlen(Foo f) { return f.v; } int k() { Foo f{4}; return strlen(f) + (int)::strlen("ab"); } }
int main() { Foo f{41}; printf("%d %d\n", close(f), close(99)); printf("%d %d\n", abs(f), abs(-3)); printf("%d\n", puts(5)); puts("hi"); printf("%d\n", q::k()); }
