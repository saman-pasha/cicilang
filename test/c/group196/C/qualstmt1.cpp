struct P { int v; P &operator*(int k) { v *= k; return *this; } };
struct O { static int s; static P p; enum { A }; int a; };
int O::s = 2; P O::p = {3};
namespace n { int x = 1; P q = {4}; typedef int I; }
int main() {
  int k = 5;
  O::p * k;
  n::q * k;
  n::I * z = &k;
  O::s * k;
  n::x * k;
  (void)z;
  return O::p.v == 15 && n::q.v == 20 ? 0 : 1;
}
