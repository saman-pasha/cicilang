#include <string.h>
struct S { char b[4]; };
int f(S &o, char (&ar)[3], S v) {
  char b[4], m[2][2];
  auto a = [&] { memset(b, 0, 10); memset(ar, 0, 14); memset(o.b, 0, 15); memset(v.b, 0, 16); memset(m[1], 0, 17); };
  auto c = [=]() mutable { memset(b, 0, 20); memset(ar, 0, 21); memset(o.b, 0, 22); memset(&v, 0, 23); auto e = [=]() mutable { memset(b, 0, 24); memset(o.b, 0, 25); }; e(); };
  auto g = [&] { auto e = [&] { memset(b, 0, 26); memset(o.b, 0, 27); }; e(); };
  auto h = [q = v]() mutable { memset(q.b, 0, 28); };
  a(); c(); g(); h(); return b[0];
}
int main() { S s; char a[3]; return f(s, a, s); }
