#include <stdio.h>
#pragma clang attribute push (__attribute__((annotate("x"))), apply_to = variable(is_global))
int a __attribute__((unused));
#pragma clang attribute pop
#pragma clang attribute push (__attribute__((section("mysec"))), apply_to = variable(is_global))
int b = 7; int c = 8;
static int sf(void) { static int s = 9; int l = 1; return s + l; }
#pragma clang attribute NS.push ([[gnu::weak]], apply_to = any(function, variable(is_global)))
int nodef(void); extern int nodefo;
#pragma clang attribute NS.pop
#pragma clang attribute push
#pragma clang attribute (__attribute__((ms_struct)), apply_to = record)
struct R { char a : 3; int b : 5; };
#pragma clang attribute pop
struct Q { char a : 3; int b : 5; };
#pragma clang attribute push (__attribute__((constructor)), apply_to = function)
void ct(void) { printf("ct\n"); }
#pragma clang attribute pop
#pragma clang attribute pop
int d = 3;
#ifdef __ELF__
extern int start[] __asm__("__start_mysec"), stop[] __asm__("__stop_mysec");
#endif
int main(void) {
#ifdef __ELF__
    printf("%d %d\n", (int)(stop - start), start[0] + start[1]);
#endif
    printf("%d %d %d %d %d\n", nodef != 0, &nodefo != 0, (int)sizeof(struct R), (int)sizeof(struct Q), sf() + a + b + c + d); return 0; }
