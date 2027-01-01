#define _GNU_SOURCE
#include <dlfcn.h>
#include <stdio.h>
int g1(void) { return 1; }
int g1(void) __attribute__((visibility("hidden")));
int g2(void) __attribute__((visibility("hidden")));
int g2(void) { return 1; }
int v1 = 1;
extern int v1 __attribute__((visibility("hidden")));
int main(void) { printf("%d %d %d\n", dlsym(RTLD_DEFAULT, "g1") != 0, dlsym(RTLD_DEFAULT, "g2") != 0, dlsym(RTLD_DEFAULT, "v1") != 0); return g1() + g2() + v1 - 3; }
