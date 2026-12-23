#include <stdio.h>
#include <string.h>
struct A { char c; int b : 30; }; struct B { char c; int : 0; int b : 3; }; struct C { short s; long b : 60; int c : 4; };
int main(void) { struct A a; memset(&a, 0, sizeof a); a.c = 1; a.b = 3; struct B b; memset(&b, 0, sizeof b); b.c = 1; b.b = 3; struct C c; memset(&c, 0, sizeof c); c.s = 1; c.b = 3; c.c = 2;
  for (unsigned i = 0; i < sizeof a; i++) printf("%02x ", ((unsigned char *)&a)[i]); puts(""); for (unsigned i = 0; i < sizeof b; i++) printf("%02x ", ((unsigned char *)&b)[i]); puts("");  for (unsigned i = 0; i < sizeof c; i++) printf("%02x ", ((unsigned char *)&c)[i]); puts(""); return 0; }
