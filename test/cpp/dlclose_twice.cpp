// A HANDLE THAT DLOPEN GAVE, CLOSED TWICE IN C++ (1.6.83)
#include <dlfcn.h>
int main() { void *h = dlopen(nullptr, RTLD_NOW); if (!h) return 1; dlclose(h); dlclose(h); return 0; }
