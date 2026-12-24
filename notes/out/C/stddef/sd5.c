#include <stddef.h>
#include <stdio.h>
#include <stdlib.h>
ptrdiff_t d; max_align_t m; wchar_t w;
int main(void) { printf("%zu %zu %zu %zu\n", sizeof d, sizeof m, sizeof w, offsetof(div_t, rem)); return NULL == 0 ? 0 : 1; }
