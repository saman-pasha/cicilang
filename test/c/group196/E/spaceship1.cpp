enum E { a, b }; enum class F { x, y };
struct P { int v; auto operator<=>(const P &) const = default; };
int main() {
  int i = 1, j = 2; double d = 1.5; int *p = &i, *q = &j;
  auto r1 = i <=> j;
  bool r2 = (d <=> 2.0) < 0;
  auto r3 = p <=> q;
  auto r4 = F::x <=> F::y;
  auto r5 = i <=> 2u;
  int k = i <=> j;
  bool c = true <=> false;
  return 0;
}
