#include <cstdio>
long l = (long)"abc", m = (long)("abc" + 1); bool b = "a" + 1; const wchar_t *w = L"abc" + 1; long n = reinterpret_cast<long>("xyz"); static bool q = &"abc"[1];
int main() { puts((char *)l); puts((char *)m); puts((char *)n); printf("%d %d %d\n", b, q, (int)*w); }
