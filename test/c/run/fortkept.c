/* fortkept.c -- the C library's copies, fills, formats and reads that clang 23 takes with no fortify word: each within its
   destination, whose size clang knows or knows not, the sizes that the destination holds to the byte, and one copy past its
   destination that clang says and that no run reaches (1.6.110) */
#include <stdio.h>
#include <string.h>
#include <strings.h>
#include <stdarg.h>
struct T { int n; char a[4]; char b[8]; };
static char gs[6];
static void vf(char *out, int n, const char *fmt, ...) { va_list ap; va_start(ap, fmt); vsnprintf(out, n, fmt, ap); va_end(ap); }
int main(int argc, char **argv) {
  char b4[4], b8[8], m[2][4], *p = b8; struct T t; static char st[3];
  memset(b8, 'x', sizeof b8);
  memcpy(b4, "abc", 4);
  printf("%s\n", b4);
  char *e = mempcpy(b8, "hello", 5); *e = 0;
  printf("%s %d\n", b8, (int)(e - b8));
  e = __builtin_mempcpy(b4, "xy", 3);
  printf("%s %d\n", b4, (int)(e - b4));
  snprintf(b4, sizeof b4, "%d", 12345);
  printf("%s\n", b4);
  strncpy(b8, "abcdefghij", sizeof b8 - 1); b8[7] = 0;
  printf("%s\n", b8);
  bzero(b8, sizeof b8);
  printf("%d %d\n", b8[0], b8[7]);
  int n = sscanf("hello world", "%3s %4c", b4, b8); b8[4] = 0;
  printf("%d %s %s\n", n, b4, b8);
  sprintf(b8, "%d", 1234567);
  printf("%s\n", b8);
  memcpy(p, "01234567", 8);
  printf("%.8s\n", b8);
  memcpy(m[1], "xyz", 4); memcpy(m[0], "abc", 4);
  printf("%s %s\n", m[0], m[1]);
  t.n = 7; memcpy(t.a, "abc", 4); memcpy(&t.b[4], "def", 4);
  printf("%d %s %s\n", t.n, t.a, &t.b[4]);
  memcpy(gs, "glob", 5); memcpy(st, "st", 3);
  printf("%s %s\n", gs, st);
  stpcpy(stpcpy(b8, "ab"), "cd");
  strcat(b8, "ef");
  printf("%s %zu\n", b8, strlen(b8));
  strncat(b8, "ghijk", 1);
  printf("%s\n", b8);
  vf(b4, sizeof b4, "%s", "vwxyz");
  printf("%s\n", b4);
  snprintf(b8, 0, "nothing");
  if (argc > 100) memcpy(b4, b8, 8);
  printf("%s %d\n", b8, argc > 100);
  return 0;
}
