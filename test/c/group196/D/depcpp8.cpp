typedef int TD __attribute__((deprecated));
struct R { TD m; };
int f(TD a) { return a; }
TD g() { return 1; }
namespace n { TD nx = 4; }
TD gx = 1;
int main() {
  typedef int TB __attribute__((deprecated));
  R r{2};
  auto v = g();
  TD *q = &r.m;
  TB y = 2;
  static TB sy = 3;
  return f(r.m) + v + *q + n::nx + gx + y + sy;
}
