#include <stdio.h>
#include <string.h>
#include <wchar.h>
static int len(const char *s) { return (int) strlen(s); }
const char *g = (char[]){"abcdef"};
int main(void) {
  char *p = (char[]){"aXXXXXX"}; puts(p); printf("%d %s\n", len((char[]){"hello world"}), (char[]){("paren")});
  char *q = (char[]){"second"}, *r = (char[]){"third one"}; printf("%s %s %s\n", p, q, r); puts(g);
  printf("%zu %zu %ls\n", sizeof((char[]){"abcdef"}), sizeof((char[]){'a', 'b'}), (wchar_t[]){L"wide"});
  unsigned char *u = (unsigned char[]){"uchar"}; printf("%s\n", (char *) u);
  return 0;
}
