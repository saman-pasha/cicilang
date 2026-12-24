#include <stdlib.h>
static void (*const volatile rel)(void *) = free;
static void (*const die)(int) = exit;
static void f(void (*die)(int)) { char *p = malloc(4); if (!p) return; p[0] = 1; die(1); }
int main(void) { f(die); return 0; }
