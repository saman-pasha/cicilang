#include <stddef.h>
#include <stdio.h>
#include <stdint.h>
#include <sys/types.h>
__attribute__((noreturn)) size_t a1;
__attribute__((noreturn)) FILE *a2;
__attribute__((noreturn)) uint8_t a3, *a4;
__attribute__((nonnull)) void f1(size_t n);
__attribute__((nonnull(1))) void f2(FILE *f, size_t n);
__attribute__((alloc_size(1))) void *f3(size_t n);
__attribute__((alloc_size(1))) void *f4(FILE *f);
__attribute__((format(printf, 1, 2))) int f5(size_t f, ...);
__attribute__((cold)) size_t a5;
__attribute__((sentinel)) void f6(size_t n);
#include <stdlib.h>
#include <stdarg.h>
#include <time.h>
#include <wchar.h>
__attribute__((noreturn)) const size_t b1 = 0;
__attribute__((noreturn)) const uint8_t *b2;
__attribute__((noreturn)) FILE *const b3 = 0;
__attribute__((noreturn)) wchar_t b4;
__attribute__((noreturn)) ptrdiff_t b5;
__attribute__((noreturn)) div_t b6;
__attribute__((noreturn)) time_t b7;
__attribute__((noreturn)) va_list b8;
__attribute__((noreturn)) int64_t b9;
__attribute__((noreturn)) uintptr_t b10;
__attribute__((noreturn)) clock_t b11;
__attribute__((noreturn)) mbstate_t b12;
__attribute__((alloc_size(1, 2))) void *g1(size_t n, size_t m);
__attribute__((alloc_size(2))) void *g2(FILE *f, int64_t n);
__attribute__((format(printf, 2, 3))) int g3(FILE *f, const char *fmt, ...);
__attribute__((nonnull)) void g4(time_t t, div_t d);
void g5(__attribute__((noreturn)) size_t n);
__attribute__((noreturn)) caddr_t b13;
__attribute__((noreturn)) const caddr_t *b14;
int main(void) { return 0; }
