// a compound assignment and a step over a conversion to a reference ([over.built]/3, /19; 1.6.214)
extern "C" int printf(const char *, ...);
struct S { int v; operator int &() { return v; } }; struct T { double v; operator double &() { return v; } operator const double &() const { return v; } }; struct P { int *q; operator int *&() { return q; } };
int main() { S s{5}; s += 3; s *= 2; s <<= 1; s++; ++s; int k = s--; printf("%d %d\n", s.v, k); T t{2.5}; t /= 2; t += s; printf("%g\n", t.v); int a[3] = {1, 2, 3}; P p{a}; p += 1; ++p; printf("%d\n", *p); s = {7}; (s += 1) = 20; printf("%d\n", s.v); }
