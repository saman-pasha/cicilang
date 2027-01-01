#include <compare>
struct A { A(int) { } A() { } }; struct B { B(int) { } B() { } }; struct C { operator int() const { return 1; } };
int operator+(const A &, const A &) { return 1; }
int operator+(const B &, const B &) { return 2; }
int operator-(const A &, int) { return 1; }
int operator-(int, const A &) { return 2; }
struct S { int operator+(int) const { return 1; }
  int operator+(double) const { return 2; } };
struct T { int operator[](int) const { return 1; }
  int operator[](double) { return 2; } };
struct U { friend int operator*(U, int) { return 1; }
  friend int operator*(U, double) { return 1; } };
struct V { int v; auto operator<=>(const V &) const = default; }; struct W { int v; std::strong_ordering operator<=>(int x) const { return v <=> x; } bool operator==(int x) const { return v == x; } }; struct Y { };
struct Ai { Ai &operator=(int) { return *this; }
  Ai &operator=(double) { return *this; } };
struct Bi { Bi &operator=(const Bi &) = delete; Bi() { } }; struct Ci { Ci &operator=(int *) { return *this; } };
struct Mi { Mi() { } int operator=(Mi &&) { return 1; } int a = 0; }; struct Ni : Mi { }; struct Di { Di() { } Di &operator=(Di &&) { return *this; } };
namespace m { struct M { int v; }; } namespace n { int operator+(m::M, int) { return 1; } template <class T> int operator-(T, m::M) { return 1; } }
int main() {
  A a; B b; C c; S s; T t; const T ct; U u; V v{1}; W w{2}; Y y, y2;
  (void)(a + b);
  (void)(a + 1);
  (void)(1 + b);
  (void)(a - a);
  (void)(c + a);
  (void)(a * 2);
  (void)(-a);
  (void)(!a);
  (void)~b;
  (void)(s + 1L);
  (void)(t[1L]);
  (void)(ct[1.5]);
  (void)(u * 1L);
  (void)(s + "a");
  (void)(ct["a"]);
  (void)(u * "a");
  (void)("a" * u);
  (void)(w < 1);
  (void)(1 < w);
  (void)(v < w);
  (void)(y < y2);
  (void)(y <=> y2);
  (void)(y == y2);
  (void)(w <=> y);
  (void)(v == 1);
  Ai ai; Bi bi, di; Ci ci; Mi mi; const Ni cn; Ni ni; Di d1, d2; m::M mm{1};
  ai = 1L;
  ai = 'c';
  ai = nullptr;
  bi = di;
  bi = Bi();
  ci = 0;
  ci = 1;
  ci = ci;
  ci = ai;
  ai += 1;
  mi = cn;
  mi = ni;
  d1 = d2;
  (void)(mm + 1);
  (void)(1 - mm);
  return 0;
}
