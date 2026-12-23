#include <stdio.h>
#include "macforce4.h"
#include "macforce5.h"
int main(void) { SAY4(3); return f4(&(int){ 1 }) + g4(&(int){ 1 }) + h4(2) + v4a + v4b; }
#define VAL5 (299 + 1)
signed char v5a = VAL5;
#undef VAL5
#define VAL5 (400 + 1)
signed char v5b = VAL5;
int e4(void) { char c = VAL5; return c + f6(); }
