/* WIDE CHARACTERS (1.6.181): C's wchar_t is the target's __WCHAR_TYPE__, an unsigned int on aarch64 Linux, and a wide
   literal L'a' and an element of L"x" have its type, which _Generic tells apart */
#include <stddef.h>
#include <stdio.h>
int main(void) {
  wchar_t w = L'a';
  printf("%d %d %d %d\n", _Generic(L'a', unsigned int: 1, int: 2, default: 3), _Generic(w, unsigned int: 1, int: 2, default: 3), _Generic(L"x"[0], unsigned int: 1, int: 2, default: 3), (int)sizeof(wchar_t));
  wchar_t m = (wchar_t)-1;
  printf("%d\n", m > 0);
  return 0;
}
