extern "C" int printf(const char *, ...); struct D { int v; int *q; int g(int k) const { return v + k; } int h(int k) { return v * k; } int go(int (D::*m)(int)) { return (*this.*m)(5) + (this->*m)(6); } int dt(int D::*w) { return *this.*w; } };
int D::*pick(int k) { return &D::v; } struct H { int D::*w[2]; D d; D *p; };
int main() { int k = 7; D d{3, &k}; printf("%d %d\n", d.go(&D::h), d.dt(&D::v)); int (D::*m)(int) const = &D::g; D *p = &d; printf("%d %d %d\n", (&d->*m)(4), (*p.*m)(5), (*&d.*m)(1));
  int D::*q = &D::v; printf("%d %d %d\n", &d->*q, *p.*q, *p.*q * 2 + -(d.*q)); int *z = &(d.*q); *z = 9; *p.*q += 1; (&d->*q)++; printf("%d\n", d.v); int *D::*r = &D::q; printf("%d %d %d\n", *(d.*r), *(&d->*r), (int)(d.*r == &k));
  D a[2] = {{1, 0}, {2, 0}}; int s = 0; for (D *e = a; e != a + 2; ) s += e++->*q; printf("%d %d\n", s, a[1].*q * 3 + a[0].*q); H h{{&D::v, &D::v}, {4, 0}, 0}; h.p = &h.d;
  printf("%d %d %d %d %d\n", d.*pick(0), h.d.*h.w[1], h.p->*h.w[0], h.p->*pick(1) + 1, !(d.*h.w[0])); (int &)(d.*h.w[0]) = 5; printf("%d %d %d\n", d.v, (char)(d.*h.w[1]), d.*h.w[0] << 1); return 0; }
