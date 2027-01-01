/* A HANDLE THAT DLOPEN GAVE, CLOSED TWICE (1.6.83) */
#include <dlfcn.h>
int main(void) { void *h = dlopen(0, RTLD_NOW); if (!h) return 1; dlclose(h); dlclose(h); return 0; }
