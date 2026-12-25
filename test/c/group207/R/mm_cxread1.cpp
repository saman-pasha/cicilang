int main() { static int c[2] = {4, 5}; static const int d[2] = {4, 5}; static constexpr int e[2] = {6, 7}; static int s = 3;
  constexpr int *p = &c[1]; constexpr const int *q = &d[1]; constexpr const int *r = &e[1]; constexpr int *t = &s; constexpr int *u = c;
  constexpr int k1 = *p;
  constexpr int k2 = *q;
  constexpr int k3 = *r;
  constexpr int k4 = *t;
  constexpr int k5 = u[1];
  constexpr int k6 = p[-1] + 1;
  constexpr int k7 = *u;
  return k3; }
