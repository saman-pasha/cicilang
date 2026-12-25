#include <stddef.h>
#include <stdio.h>
#undef NULL
#define NULL 0
#include <stddef.h>
#include <time.h>
#undef NULL
#include <locale.h>
int main(void) { wchar_t w = 1; printf("%d %d\n", (int)w, NULL == 0); return 0; }
