// a scope guard, a small any, type erasure by a table of functions, placement new
extern "C" int printf(const char *, ...);
inline void *operator new(unsigned long, void *p) noexcept { return p; }
namespace util {
  template <class T> struct remove_ref { using type = T; }; template <class T> struct remove_ref<T &> { using type = T; }; template <class T> struct remove_ref<T &&> { using type = T; };
  template <class T> constexpr typename remove_ref<T>::type &&move(T &&t) noexcept { return static_cast<typename remove_ref<T>::type &&>(t); }
  template <class T> constexpr T &&forward(typename remove_ref<T>::type &t) noexcept { return static_cast<T &&>(t); }
}
template <class F> class Guard { F f_; bool on_ = true; public: explicit Guard(F f) : f_(util::move(f)) {} Guard(Guard &&o) : f_(util::move(o.f_)), on_(o.on_) { o.on_ = false; } ~Guard() { if (on_) f_(); } void dismiss() { on_ = false; } };
template <class F> Guard(F) -> Guard<F>;
template <class F> Guard<F> on_exit(F f) { return Guard<F>(util::move(f)); }
class Shape {
  struct Table { double (*area)(const void *); void (*copy)(void *, const void *); void (*kill)(void *); const char *name; };
  template <class T> static constexpr Table table = { [](const void *p) { return static_cast<const T *>(p)->area(); }, [](void *d, const void *s) { ::new (d) T(*static_cast<const T *>(s)); }, [](void *p) { static_cast<T *>(p)->~T(); }, T::name };
  alignas(16) unsigned char buf_[48]; const Table *t_;
public:
  template <class T> Shape(T t) : t_(&table<T>) { static_assert(sizeof(T) <= sizeof buf_); ::new (static_cast<void *>(buf_)) T(util::move(t)); }
  Shape(const Shape &o) : t_(o.t_) { t_->copy(buf_, o.buf_); }
  Shape &operator=(const Shape &o) { if (this != &o) { t_->kill(buf_); t_ = o.t_; t_->copy(buf_, o.buf_); } return *this; }
  ~Shape() { t_->kill(buf_); }
  double area() const { return t_->area(buf_); } const char *name() const { return t_->name; }
};
struct Sq { double s; static constexpr const char *name = "square"; double area() const { return s * s; } };
struct Rc { double w, h; static constexpr const char *name = "rect"; double area() const { return w * h; } ~Rc() { ++dead; } static inline int dead = 0; Rc(double a, double b) : w(a), h(b) {} Rc(const Rc &) = default; };
int main() {
  Guard g([] { printf("bye\n"); });
  { auto h = on_exit([&] { printf("inner\n"); }); auto k = on_exit([] { printf("never\n"); }); k.dismiss(); }
  Shape a = Sq{3}, b = Rc(2, 5); Shape c = a; c = b;
  const Shape all[] = {a, b, c}; for (const Shape &s : all) printf("%s %g\n", s.name(), s.area());
  printf("%d\n", Rc::dead > 0);
}
