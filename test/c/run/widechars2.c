/* WIDE CHARACTERS WITH NO <stddef.h> (1.6.181): a wide literal L'...' and an element of L"..." have the target's wchar_t
   where no header names the type -- an unsigned int on aarch64 Linux, so one less than L'\0' is no negative value */
#include <stdio.h>
int main(void) {
  printf("%d %d\n", L'\0' - 1 > 0, L"\0"[0] - 1 > 0);
  printf("%d %d\n", (int)sizeof(L'a' + 0LL), (int)sizeof(L"ab"[1] - 1));
  return 0;
}
