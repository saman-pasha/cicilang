// 1.6.214: each value form under a comma and a cast to void
extern "C" int printf(const char *, ...); template <class T> T &&dv(); struct No {}; struct Al { int k; Al operator+(int) const; bool operator==(const Al &) const; int operator*() const; int operator()(int) const; int operator[](int) const; Al &operator++(); Al &operator=(int); operator bool() const; void m() const; }; void fn(const Al &); 
#define P(n, e) template <class T> auto n(int) -> decltype(e, 1) { return 1; } template <class T> int n(...) { return 0; }
#define Q(n, e) template <class T> auto n(int) -> decltype(void(e)) *{ return (void *)8; } template <class T> int *n(...) { return nullptr; }
P(a1, dv<T>() + 1) P(a2, dv<T>() == dv<T>()) P(a3, *dv<T>()) P(a4, dv<T>()(1)) P(a5, dv<T>()[0]) P(a6, ++dv<T &>()) P(a7, dv<T &>() = 1) P(a8, fn(dv<T>())) P(a9, static_cast<bool>(dv<T>())) P(b1, dv<T>().m()) P(b2, !dv<T>()) P(b3, dv<T>() ? 1 : 0) P(b4, T{1}) P(b5, new T(1)) P(b6, dv<T>()->k)
Q(c1, dv<T>() + 1) Q(c2, dv<T>() == dv<T>()) Q(c3, *dv<T>()) Q(c4, dv<T>()(1)) Q(c5, dv<T>()[0]) Q(c6, ++dv<T &>()) Q(c7, dv<T &>() = 1) Q(c8, fn(dv<T>())) Q(c9, static_cast<bool>(dv<T>())) Q(d1, dv<T>().m()) Q(d2, !dv<T>()) Q(d3, dv<T>().k)
#define S(n) printf("%s %d%d\n", #n, n<Al>(0), n<No>(0));
#define R(n) printf("%s %d%d\n", #n, n<Al>(0) != nullptr, n<No>(0) != nullptr);
int main() { S(a1) S(a2) S(a3) S(a4) S(a5) S(a6) S(a7) S(a8) S(a9) S(b1) S(b2) S(b3) S(b4) S(b5) S(b6) R(c1) R(c2) R(c3) R(c4) R(c5) R(c6) R(c7) R(c8) R(c9) R(d1) R(d2) R(d3) }
