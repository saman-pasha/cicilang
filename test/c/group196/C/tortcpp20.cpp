// signals and slots by member pointers, observers, bit flags with operators
extern "C" int printf(const char *, ...);
enum class Flag : unsigned { None = 0, Read = 1, Write = 2, Exec = 4, All = Read | Write | Exec };
constexpr Flag operator|(Flag a, Flag b) { return Flag(unsigned(a) | unsigned(b)); } constexpr Flag operator&(Flag a, Flag b) { return static_cast<Flag>(static_cast<unsigned>(a) & static_cast<unsigned>(b)); }
constexpr Flag operator~(Flag a) { return Flag(~unsigned(a) & unsigned(Flag::All)); } constexpr Flag &operator|=(Flag &a, Flag b) { return a = a | b; } constexpr bool any(Flag f) { return f != Flag::None; }
template <class Sig> class Slot; template <class R, class... A> class Slot<R(A...)> {
  void *o_ = nullptr; R (*f_)(void *, A...) = nullptr;
public: template <class C, R (C::*M)(A...)> static Slot bind(C *c) { Slot s; s.o_ = c; s.f_ = [](void *o, A... a) -> R { return (static_cast<C *>(o)->*M)(a...); }; return s; }
  template <R (*F)(A...)> static Slot bind() { Slot s; s.f_ = [](void *, A... a) -> R { return F(a...); }; return s; }
  R operator()(A... a) const { return f_(o_, a...); } explicit operator bool() const { return f_; } };
template <class... A> class Signal { Slot<void(A...)> s_[4]; int n_ = 0; public: Signal &operator+=(Slot<void(A...)> s) { s_[n_++] = s; return *this; } void operator()(A... a) const { for (int i = 0; i < n_; ++i) s_[i](a...); } int count() const { return n_; } };
struct Button { Signal<int, Flag> clicked; void press(int x) { clicked(x, Flag::Read | Flag::Exec); } };
struct Counter { int total = 0; void add(int x, Flag f) { total += x * (any(f & Flag::Exec) ? 2 : 1); } }; void log(int x, Flag f) { printf("log %d %u\n", x, unsigned(f)); }
struct Base { virtual int f(int x) { return x; } virtual ~Base() {} }; struct Der : Base { int f(int x) override { return x * 3; } };
int twice(int (Base::*pm)(int), Base &b, int x) { return (b.*pm)((b.*pm)(x)); }
int main() {
  Button b; Counter c; b.clicked += Slot<void(int, Flag)>::bind<Counter, &Counter::add>(&c); b.clicked += Slot<void(int, Flag)>::bind<log>();
  b.press(3); b.press(4); printf("%d %d\n", c.total, b.clicked.count()); Der d; printf("%d\n", twice(&Base::f, d, 2));
  Flag f = Flag::None; f |= Flag::Write; f |= Flag::Read; printf("%u %u %d\n", unsigned(~f), unsigned(f), any(f & Flag::Exec)); int Counter::*pt = &Counter::total; c.*pt += 1; printf("%d\n", (&c)->*pt);
  static_assert(~(Flag::Read | Flag::Write) == Flag::Exec);
}
