// a for's condition variable of a class type that its step names, its destructor after the step, and continue in a nested
// loop and in a switch (1.6.80)
#include <cstdio>
int k = 3;
struct C {
  int v;
  C(int x) : v(x) { std::printf("make %d\n", v); }
  ~C() { std::printf("drop %d\n", v); }
  explicit operator bool() const { return v != 0; }
};
C nextc() { return C(k--); }
int main() {
  int u = 0;
  for (; C c = nextc(); std::printf("step %d\n", c.v)) {
    for (int j = 0; j < 3; j++) { if (j == 1) continue; u += j; }
    switch (c.v) { case 2: continue; default: break; }
    u += 100;
  }
  std::printf("%d\n", u);
  return 0;
}
