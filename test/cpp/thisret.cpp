// A constructor and a destructor that is not the deleting one return `this' on Apple's arm64 (1.6.177): a class with its key
// function, a derived class, a class with a virtual base, a template's instance, an unnamed namespace's class and a local class
struct Shape { int id; Shape(int i) : id(i) { if (i < 0) return; id = i + 1; } virtual ~Shape(); virtual int area() const { return 0; } };
Shape::~Shape() { __builtin_printf("~Shape %d\n", id); }
struct Sq : Shape { int s; Sq(int i, int k) : Shape(i), s(k) {} ~Sq() {} int area() const override { return s * s; } };
struct VB { int v; VB() : v(4) {} virtual ~VB() {} };
struct Mid : virtual VB { int m; Mid(int k) : m(k) {} ~Mid() { __builtin_printf("~Mid %d\n", m); } };
struct Low : Mid { Low() : Mid(6) {} ~Low() {} };
template <class T> struct TT { T v; TT(T x) : v(x) {} ~TT() {} };
namespace { struct An { An() {} ~An() {} }; }
int main() {
  Shape *p = new Sq(1, 2); int a = p->area(); delete p;
  Low *w = new Low; int b = w->m + w->v; delete w;
  TT<int> t(3); An an; { struct Loc { Loc() {} ~Loc() {} } l; }
  return a + b + t.v;
}
