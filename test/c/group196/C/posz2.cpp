#include <stdio.h>
#include <string.h>
#define PO(n) __attribute__((pass_object_size(n)))
#define DP(n) __attribute__((pass_dynamic_object_size(n)))
struct S { char h[4]; char t[8]; };
__attribute__((noinline)) int f0(void *const p PO(0)) { return (int)__builtin_object_size(p, 0); }
__attribute__((noinline)) int f1(const char *const p PO(1)) { return (int)__builtin_object_size(p, 1); }
__attribute__((noinline)) int f2(void *const p PO(2)) { return (int)__builtin_object_size(p, 2); }
__attribute__((noinline)) int f3(void *const p PO(3)) { return (int)__builtin_object_size(p, 3); }
__attribute__((noinline)) int m(int a, void *const p PO(0), int b, char *const q PO(1), double d, ...) { return a + b + (int)__builtin_object_size(p, 0) * 100 + (int)__builtin_object_size((void *)q, 1) * 10000 + (int)d; }
__attribute__((noinline)) static int w(void *const p PO(0)) { return f0(p); }
__attribute__((noinline)) int c01(void *const p PO(0)) { return (int)__builtin_object_size(p, 1); }
__attribute__((noinline)) int c10(void *const p PO(1)) { return (int)__builtin_object_size(p, 0); }
__attribute__((noinline)) int plain(void *p) { return f0(p) + 10 * f2(p); }
__attribute__((noinline)) int dy(void *const p DP(0)) { return (int)__builtin_dynamic_object_size(p, 0); }
int cnt; char big[64]; char *next(void) { cnt++; return big; }
static void safecpy(void *const d PO(0), const void *s, size_t n) { if (__builtin_object_size(d, 0) < n) { printf("overflow %zu < %zu\n", __builtin_object_size(d, 0), n); return; } memcpy(d, s, n); }
int main(void) { char b[7]; struct S s; int i = 2; void *np = 0;
  printf("%d %d %d %d\n", f0(b), f1(b), f2(b), f3(b));
  printf("%d %d %d %d\n", f0(&s), f1(s.h), f2(s.h), f3(s.t));
  printf("%d %d %d\n", f0(b + 2), f1(&b[3]), f1(&s.t[1]));
  printf("%d\n", m(1, b, 2, s.t, 3.0, 4, 5));
  printf("%d %d %d\n", w(b), c01(b), c10(b));
  printf("%d\n", plain(b));
  printf("%d\n", f0(next())); printf("%d\n", cnt);
  printf("%d %d\n", f0((void *)"hello"), f0(np));
  safecpy(b, "abcdefghijk", 11); safecpy(b, "abc", 4); printf("%s\n", b);
  char *q = b; q += 1; printf("%d\n", f0(q++)); printf("%d\n", (int)(q - b));
  return 0; }
