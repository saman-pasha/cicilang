extern "C" int printf(const char *, ...); struct Emp { int id; double pay; int f(char) const { return id; } }; int neg(int x) { return -x; } constexpr int gk = 4; int go = 9;
template <auto F> struct Fn; template <class R, class... As, R (*F)(As...)> struct Fn<F> { static constexpr int n = sizeof...(As); static R call(As... a) { return F(a...); } }; template <class R, class C, class... As, R (C::*F)(As...) const> struct Fn<F> { static constexpr int n = 10 + sizeof...(As); static R call(const C &c, As... a) { return (c.*F)(a...); } };
template <auto P> struct Ptr; template <class T, T *P> struct Ptr<P> { static T get() { return *P; } }; 
int main() { Emp e{7, 1}; printf("%d %d %d %d %d\n", Fn<neg>::n, Fn<neg>::call(3), Fn<&Emp::f>::n, Fn<&Emp::f>::call(e, 'c'), Ptr<&go>::get()); }
