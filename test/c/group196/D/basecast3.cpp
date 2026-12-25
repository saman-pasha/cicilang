extern "C" int printf(const char *, ...);
namespace n { struct A { int a = 1; }; struct B { int b = 2; }; struct D : A, B { int d = 4; }; inline D gd; B &rb = gd; B *pb = static_cast<B *>(&gd); struct S { static B *sp; static B &sr; static inline B *si = static_cast<B *>(&gd); }; B *S::sp = static_cast<B *>(&gd); B &S::sr = static_cast<B &>(gd); }
struct Shape { virtual int area() const = 0; virtual ~Shape() {} }; struct Named { const char *nm; Named(const char *n) : nm(n) {} virtual const char *name() const { return nm; } virtual ~Named() {} };
struct Sq : Shape, Named { int s; Sq(int k) : Named("sq"), s(k) {} int area() const override { return s * s; } }; struct Rc : Shape, Named { int w, h; Rc(int a, int b) : Named("rc"), w(a), h(b) {} int area() const override { return w * h; } const char *name() const override { return "RC"; } };
static Sq sq(3); static Rc rc(2, 5);
static const Shape *const shapes[] = {&sq, &rc}; static const Named *names[] = {&sq, &rc}; static const Named &nr = rc; static Named *const *none = nullptr;
template <class T> struct Reg { static T *inst; static Named *as; }; template <class T> T *Reg<T>::inst = nullptr; template <class T> Named *Reg<T>::as = static_cast<Named *>(&rc);
int main() {
  printf("%d %d %d %d %d\n", n::rb.b, n::pb->b, n::S::sp->b, n::S::sr.b, n::S::si->b);
  for (int i = 0; i < 2; i++) printf("%d %s ", shapes[i]->area(), names[i]->name());
  printf("%s %s %d\n", nr.name(), Reg<Rc>::as->name(), none == nullptr);
  const Named *np = names[1]; const Rc *back = static_cast<const Rc *>(np); const Shape *cross = dynamic_cast<const Shape *>(np); printf("%d %d %d\n", back->h, cross->area(), cross == shapes[1]);
  return 0;
}
