#include <stdio.h>
void t(int x) { println("x"); print("y"); }
void u(int x) { print("%d\n", x); }
void print(const char *f, int);
void print(const char *f);
void println(const char *f);
