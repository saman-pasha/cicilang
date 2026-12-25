struct D { int v; int g(int k) const { return v + k; } int h(int k) { return v; } void lr(int) & {} void rr(int, char) && {} void cv() const volatile {} static int s(int); int n(int) noexcept { return 1; } int va(int, ...) { return 2; } }; D mk() { return D{1}; }
int main() { D d{3}; const D cd{4}; volatile D vd{5}; const volatile D cvd{6}; int (D::*m)(int) = &D::h; int (D::*g)(int) const = &D::g; void (D::*l)(int) & = &D::lr; void (D::*r)(int, char) && = &D::rr; int (D::*va)(int, ...) = &D::va; int D::*q = &D::v;
  (cd.*m)(1);
  (vd.*m)(1);
  (cvd.*m)(1);
  (vd.*g)(1);
  (cd.*l)(1);
  (mk().*l)(1);
  (d.*r)(1, 'c');
  (d.*va)();
  (d.*m)(1, 2);
  (d.*m)("x");
  (d.*m)(d);
  (d.*q)(3);
  (d.*m)(1.5);
  d.*m;
  int k = d.*m;
  return 0; }
