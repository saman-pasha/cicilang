#include <cstdio>
#include <string>
#include <utility>
struct string { int k; string(int k = 0) : k(k) { } struct at { int i; int get() const { return i; } }; int f() const { return k; } string dup() const; }; string string::dup() const { return string(k * 2); }
struct string_view { int k; }; struct X { string st; string_view a[2]; int g() const { return st.k + st.f() + a[1].k; } }; int f(string q) { return q.k; } enum class wstring { one, two };
struct B { int operator()() & { return 1; } int operator()() const & { return 2; } int operator()() && { return 3; } int operator()() const && { return 4; } int operator[](int) & { return 1; } int operator[](int) const & { return 2; } int operator[](int) && { return 3; } int operator*() & { return 1; } int operator*() && { return 3; } int operator*() const & { return 2; } int operator+(int) & { return 1; } int operator+(int) && { return 3; } int operator+(int) const & { return 2; } int f() & { return 1; } int f() && { return 3; } int f() const & { return 2; } };
template <class F, class... A> int call(F &&f, A &&...a) { return std::forward<F>(f)(std::forward<A>(a)...); } template <class F> int sub(F &&f) { return std::forward<F>(f)[1] * 100 + *std::forward<F>(f) * 10 + (std::forward<F>(f) + 1); } template <class F> int mem(F &&f) { return std::forward<F>(f).f(); }
int main() {
  X x{string(3), {{1}, {2}}}; std::string s = "ab"; string t{4}; string::at i{5}; printf("%d %d %d %d %d %d\n", x.g(), (int)s.size(), t.k, f(t), t.dup().k, i.get()); std::string_view v = s; printf("%d %d\n", (int)v.size(), wstring::two == wstring::two);
  B b; const B cb; printf("%d %d %d %d\n", call(b), call(cb), call(B()), call(std::move(cb))); printf("%d %d %d\n", sub(b), sub(cb), sub(B())); printf("%d %d %d\n", mem(b), mem(cb), mem(B())); printf("%d %d\n", std::move(b)[1], *std::move(b));
  return 0;
}
