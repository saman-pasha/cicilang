/* the same in C++: a program's own operator, a template at its definition and in its instances (1.6.196) */
struct S { bool operator+(int) const; explicit operator bool() const; };
struct U { operator bool() const; };
struct W { int x; };
int operator*(W, U);
int g(int);
template <class T> int t(T x, bool b, int k) {
  int a = k + b ? 1 : 2;
  a += x + b ? 1 : 2;
  a += k * (x == 2) ? 1 : 2;
  return a;
}
template <class T> int t2(int k, bool b) { return k + b ? 1 : 2; }
struct M { bool m; int k; int f() { return k - m ? 1 : 2; } };
int main() {
  int k = 3; bool b = k > 2; S s; U u; W w{1}; int *p = &k;
  int a = k + b ? 2 : 3;
  a += s + b ? 1 : 2;
  a += k + u ? 1 : 2;
  a += w * u ? 1 : 2;
  a += 2 + 1 + b
      ? 1
      : 2;
  a += k ^ (b) ? 1 : 2;
  a += k | a == 2 ? 1 : 2;
  if (k % b ? 1 : 0) a++;
  auto l = [&] { return a + b ? 1 : 2; };
  a += 1 + p ? 1 : 2;
  a += k + b ? k - b ? 1 : 2 : k & b ? 3 : 4;
  return a + t(1, true, 2) + t(2.0, false, 1) + l() + t2<int>(1, b) + t2<char>(1, b) + M{true, 1}.f();
}
struct C { int v; C(int x) : v(x) {} C(const C &o) : v(o.v) {} ~C() {} };
int take(C c) { return c.v; }
int refs(int k, bool b, int x, int y) {
  int &r = k + b ? x : y;
  C c = k - b ? C(1) : C(2);
  C d(3);
  return r + c.v + take(k * b ? C(1) : C(2)) + take(k + b ? c : d) + (k - b ? c : d).v;
}
int bits(int k, bool b, C c) { return take(k & k == 2 ? c : C(4)) + (k << 1 + take(c)); }
