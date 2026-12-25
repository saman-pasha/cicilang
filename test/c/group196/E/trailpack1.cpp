// a parameter pack's name in a trailing result beside a class's member of its name (1.6.219)
template <class T> struct Two { T a, b; }; template <class F, class... A> auto call(F f, A &&...a) -> decltype(f(static_cast<A &&>(a)...)) { return f(static_cast<A &&>(a)...); }
template <class F, class... A> auto cast(F f, A... b) -> decltype(f((A)b...)) { return f(b...); } int main() { Two<int> t{1, 2}; int i = 4; return call([](int x, int &y) { return x + ++y; }, 3, i) + cast([](int x) { return x; }, t.a) + i; }
