#include <stdio.h>
#include <stddef.h>
#include <signal.h>
#include <stddef.h>
ptrdiff_t d; max_align_t m; wchar_t w; size_t z = 4; char *n = NULL;
int main(void) { printf("%zu %zu %zu %zu\n", sizeof d, sizeof m, sizeof w, z); return 0; }
