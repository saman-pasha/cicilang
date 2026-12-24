#include <stdio.h>
#define A(...) __attribute__((__VA_ARGS__))
int cm A(common); int cm3[3] A(__common__);
A(noinline) void *fr(void) { return __builtin_frame_address(0); }
A(patchable_function_entry(3)) int pf(int x) { return x; }
A(patchable_function_entry(5, 2)) int pg(int x) { return x; }
static int isnop(const unsigned char *p) { if (p[0] == 0xf3 && p[1] == 0x0f && p[2] == 0x1e) p += 4; return p[0] == 0x90 || (p[0] == 0x0f && p[1] == 0x1f) || (p[0] == 0x66 && p[1] == 0x90); }
int main(void) { printf("%d %d %d\n", cm, cm3[1], fr() != __builtin_frame_address(0)); 
#ifdef __x86_64__
  printf("%d %d\n", isnop((const unsigned char *)pf), isnop((const unsigned char *)pg));
  printf("%d %d\n", isnop((const unsigned char *)fr), isnop((const unsigned char *)pg - 2));
#endif
  return 0; }
