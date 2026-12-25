extern "C" int printf(const char *, ...);
struct S { static int k; static const char *nm; static constexpr int c = 7; static struct T { int z; } t; auto get() const { return k + c; } static auto n() { return nm[0]; } auto &rk() { return k; } auto z() { return t.z; } decltype(auto) rr() { return (k); } static auto lam() { return [] { return k * 2; }; } };
int S::k = 5; const char *S::nm = "nm"; S::T S::t = {11};
template <class T> struct W { static T v; static int n; auto get() { ++n; return v; } }; template <class T> T W<T>::v = 9; template <class T> int W<T>::n; struct D : S { auto up() { return ++k; } };
int main() { S s; s.rk() = 6; s.rr()++; printf("%d %c %d %d %d\n", s.get(), S::n(), s.z(), D().up(), S::lam()()); W<long> w; printf("%ld %zu %d\n", w.get(), sizeof(w.get()), W<long>::n); }
