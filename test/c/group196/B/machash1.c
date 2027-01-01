#include <stdio.h>
#include <string.h>
#define LOGA(f, args...) printf(f "\n", ##args)
#define LOGO(f, ...) printf(f "\n" __VA_OPT__(,) __VA_ARGS__)
#define LOG2(lv, f, ...) do { printf("[" #lv "] " f "\n", ##__VA_ARGS__); } while (0)
#define JOIN(a, b) a##b
#define JOIN2(a, b) JOIN(a, b)
#define CALL(n, ...) JOIN(print, n)(__VA_ARGS__)
#define FLD(x) p.x##_v
#define EMPTY_PASTE(a, b, c) a##b##c
#define STR(x) #x
#define SHOWS(x) printf("%d " STR(x) " %s\n", x, x)
struct S { int a_v; };
int main(void) {
  struct S p = { 1 };
  int n = 3;
  LOGA("%s", n);
  LOGA("plain");
  LOGO("%s", n);
  LOGO("none");
  LOG2(info, "%s", n);
  LOG2(info, "x");
  JOIN(prin, tf)("%s\n", n);
  JOIN2(prin, tf)("%s\n", n);
  CALL(f, "%s\n", n);
  printf("%s\n", FLD(a));
  EMPTY_PASTE(print, , f)("%s\n", n);
  SHOWS(n);
  return 0;
}
