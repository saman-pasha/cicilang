// what a compound assignment gives back to its place (1.6.218; [expr.assign]/6): a pointer for an integer, an int for an enumeration, and nullptr
int k; unsigned u; char c; float x; int *p; enum E { A } e; long l; typedef unsigned char U; int g(int); enum F { F1 }; F f; int arr[3]; bool b;
void f1() {
  k += "a";
  k -= p;
  u *= "a";
  c |= p;
  x += p;
  p += "a";
  p -= p;
  k += p;
  e += 1;
  k <<= "a"; }
void f2() { U v = 1;
  v += &v;
  l += &l;
  k += *&p;
  k += g;
  k += arr;
  k += p + 1; }
void f3() {
  k += nullptr;
  x -= nullptr;
  k *= nullptr;
  p += nullptr; }
void f4(short s, float y) {
  f += l;
  f |= u;
  f += s;
  f *= y;
  f &= ~1ul;
  f |= F1;
  f <<= 1; }
template <class T> void f5(T t) {
  t += "a"; }
void f6() { f5(1); }
