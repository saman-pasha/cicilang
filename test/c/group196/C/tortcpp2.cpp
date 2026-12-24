extern "C" int printf(const char *, ...);
struct Shape { virtual ~Shape() { printf("~Shape "); } virtual double area() const = 0; virtual Shape *clone() const = 0; virtual const char *name() const { return "shape"; } int id = next++; static int next; };
int Shape::next = 1;
struct Named { const char *n; Named(const char *s) : n(s) {} virtual const char *tag() { return n; } virtual ~Named() { printf("~Named(%s) ", n); } };
struct Circle : Shape { double r; explicit Circle(double x) : r(x) {} double area() const override { return 3 * r * r; } Circle *clone() const override { return new Circle(*this); } const char *name() const override { return "circle"; } };
struct Sq final : Named, Shape { double s; Sq(double x) : Named("sq"), s(x) {} double area() const override { return s * s; } Sq *clone() const override { return new Sq(*this); } const char *tag() override { return "SQ"; } };
struct Base { int b = 1; int get() { return b; } int add(int x) { return b + x; } virtual int vf() { return 10; } }; struct Der : Base { int d = 2; int vf() override { return 20 + Base::vf(); } int add(int x) { return d - x; } };
struct Top { int t; Top(int x) : t(x) { printf("Top%d ", x); } }; struct L : virtual Top { L() : Top(1) { printf("L "); } }; struct R : virtual Top { R() : Top(2) { printf("R "); } }; struct Bot : L, R { Bot() : Top(3) { printf("Bot\n"); } };
double total(Shape *const *s, int n) { double r = 0; for (int i = 0; i < n; i++) r += s[i]->area(); return r; }
struct Ctr { int v = 0; Ctr &operator++() { ++v; return *this; } Ctr operator++(int) { Ctr o = *this; ++v; return o; } int operator()(int a, int b = 5) { return v * a + b; } Ctr *operator->() { return this; } };
int main() {
  Circle c0(1); Sq c1(2), c2(c1); Shape *a[3] = { &c0, &c1, &c2 };
  printf("%g %s %s %d %d\n", total(a, 3), a[0]->name(), a[1]->name(), a[2]->id, Shape::next);
  Sq *q = dynamic_cast<Sq *>(a[1]); Circle *c = dynamic_cast<Circle *>(a[1]); Named *n = dynamic_cast<Named *>(a[2]); printf("%d %d %s %d\n", q != nullptr, c == nullptr, n->tag(), static_cast<Shape *>(q) == a[1]);
  printf("\n");
  int (Base::*pm)(int) = &Base::add; int Base::*pd = &Base::b; int (Base::*pv)() = &Base::vf; Der d; Base *b = &d; printf("%d %d %d %d %d\n", (d.*pm)(4), (b->*pv)(), d.*pd, d.add(1), (b->*&Base::get)());
  Bot x; printf("%d %d %d\n", x.t, static_cast<L &>(x).t, (static_cast<R *>(&x))->t);
  Ctr k; ++k; Ctr o = k++; printf("%d %d %d %d %d\n", o.v, k.v, k(2), k(2, 1), k->v);
  try { dynamic_cast<Circle &>(*static_cast<Shape *>(&c1)); printf("no\n"); } catch (...) { printf("bad cast\n"); }
}
