#include <stdio.h>
#include <stdarg.h>
static void e(const char *f, ...) { va_list ap; va_start(ap, f); __builtin_vfprintf(stdout, f, ap); va_end(ap); }
int main(void) { __builtin_fprintf(stdout, "%d %s\n", 3, "x"); e("%d-%d\n", 1, 2); FILE *f = tmpfile(); if (!f) return 1; __builtin_fprintf(f, "%d", 42); rewind(f); int k = 0; __builtin_fscanf(f, "%d", &k); fclose(f); __builtin_printf("%d\n", k); return 0; }
