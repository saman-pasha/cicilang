struct B { int f(int); int c(int) const; int r(int) &; int o(int); int o(double); void v(); static int s(int); int n(int) noexcept; }; struct D : B { int f(double); int e(int); }; typedef B TB;
int main() { int (B::*a)(int) = &D::e; int (B::*b)(double) = &B::f; void (B::*c)(int) = &B::f; int (B::*d)(int, int) = &B::f;
 int (B::*e)(int) = &B::c;
 int (B::*g)(int) const = &B::f; int (B::*h)(int) = &B::r; int (B::*i)(int) = &B::o; int (B::*j)(double) = &B::o; int (TB::*k)(int) = &B::f; int (*l)(int) = &B::s; int (D::*m)(double) = &D::f; int (D::*n)(int) = &B::f; void (B::*o)() = &D::v; int (B::*q)(int) noexcept = &B::f; int (B::*r)(int) = &B::n;
 e = &B::c; a = &D::e; b = a; return 0; }
