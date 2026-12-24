// the pointer that a local reference names, read after the block of the object it was given
#include <cstdio>
int main() { int *p = nullptr; int *&r = p; { int x = 3; r = &x; } std::printf("%d\n", *p); return 0; }
