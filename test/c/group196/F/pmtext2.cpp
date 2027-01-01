struct D { int v; int h(int k) const & noexcept { return 0; } int g(int k) const { return k; } int n(int k) volatile { return k; } }; int fn(int (D::*)(int) const noexcept);
int main() { int (D::*p)(int) const noexcept = &D::g;
  int (D::*q)(int) const = &D::g; q = &D::n;
  p = q;
  int (D::*r)(int) & = &D::h;
  int x = fn(&D::g) + fn(q);
  return x; }
int (D::*rt())(int) noexcept { return &D::g; }
int (D::*g)(int) const volatile = &D::g;
