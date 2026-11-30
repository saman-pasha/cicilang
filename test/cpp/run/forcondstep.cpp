// a for's condition declaration that its step names (1.6.79): an int, a long beside an init-statement, a pointer to const,
// and a continue that reaches the step
#include <cstdio>
int k = 5;
int next() { return k--; }
const char *txt[] = {"a", "bb", "ccc", nullptr};
int ix = 0;
const char *nexts() { return txt[ix++]; }
int main() {
  int s = 0, t = 0, v = 0;
  for (; int x = next(); s += x) { if (x == 3) continue; s += 100; }
  for (int i = 0; long y = 3 - i; i++, t += (int)y * 10) t += 1;
  for (; const char *p = nexts(); v += (int)(p[0] - 'a')) v += 100;
  std::printf("%d %d %d %d\n", s, k, t, v);
  return 0;
}
