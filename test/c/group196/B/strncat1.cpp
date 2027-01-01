#include <cstring>
#include <string.h>
struct S { char b[8]; int m(const char *s) { strncat(b, s, sizeof(b)); std::strncat(b, s, sizeof b - strlen(b)); return b[0]; } };
template <int N> int t(const char *s) { char c[N] = ""; strncat(c, s, sizeof(c)); return c[0]; }
int main(int, char **v) {
  char b[4] = ""; char *s = v[0];
  strncat(b, s, sizeof(b)); strncat(b, s, sizeof(b) - strlen(b)); strncat(b, s, sizeof(s));
  strncat(b, "abc", sizeof(b) - strlen(b) - 1);
  S o{}; return o.m(s) + b[0] + t<4>(s);
}
