extern "C" int printf(const char *, ...);
struct T { static constexpr int k = 3; char v; enum { E = 4 }; int f(); };
int main() {
  int q = 1;
  struct L { int q[5]; char &r; enum { M = sizeof(q), R = sizeof(r) }; char a[sizeof(q) + 1]; int g(char q) { return sizeof(q); } int h() { return sizeof(q); } int d(int n) { double q = n; return sizeof(q); } };
  struct B { char big[7]; };
  struct D : B { enum { N = sizeof(big) }; struct In { short s; enum { P = sizeof(s) }; } in; enum { Q = sizeof(in) }; int z = sizeof(big) + sizeof(in.s); };
  printf("%d %d %d %d\n", L::M, L::R, (int) sizeof(q), (int) sizeof(L)); D d; char c = 'c'; L l{{1, 2, 3, 4, 5}, c, {}};
  printf("%d %d %d %d %d %d %d\n", D::N, D::In::P, D::Q, d.z, l.g('a'), l.h(), l.d(3));
}
