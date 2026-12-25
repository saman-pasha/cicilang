typedef int foo; typedef unsigned int bar;
static foo x = 1; const foo y = 2; extern foo z; foo z = 3;
static int g(void) { static foo k = 4; const bar b = 5; return k + b; }
int main(void) { return x + y + z + g() - 15; }
