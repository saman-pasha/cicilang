// ... and under a default the outer local is no member of the closure (1.6.218)
#include <cstdio>
int main() {
  double R = 0.5; int k = 4;
  auto l = [=] { enum M : short { R = 3 }; M r = R; return (int)r; };
  auto m = [=] { int s = (int)(R * 4); enum { R = 5 }; return s + R; };
  auto n = [&] { typedef enum { k = 7 } e; e v = k; return (int)v; };
  std::printf("%d %d %d %d %d %d\n", (int)sizeof(l), l(), (int)sizeof(m), m(), (int)sizeof(n), n());
}
