#include <stdio.h>
#pragma clang section data="mydata" text="mytext" bss="mybss" rodata="myro"
int a = 1; int z; const int k = 3; int f(void) { return a; }
#pragma clang section data="" text="" bss="" rodata=""
int b = 1; int g(void) { return b; }
extern int __start_mydata, __stop_mydata;
int owns(void) { static int s = 5; return s; }
int main(void) { printf("%d\n", (int)(&__stop_mydata - &__start_mydata)); return f() - g(); }
