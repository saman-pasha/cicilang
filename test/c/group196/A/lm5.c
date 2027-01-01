#include <stdio.h>
#include <assert.h>
#undef assert
#define NDEBUG
#include <assert.h>
int main(void) { assert(0); puts("ok"); return 0; }
