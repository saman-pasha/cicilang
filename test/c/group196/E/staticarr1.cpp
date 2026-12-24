extern "C" int printf(const char *, ...);
struct S { int a; constexpr S(int x) : a(x * 2) {} }; struct D { int a; D(int x) : a(x + 1) { printf("+%d ", a); } D(const D &o) : a(o.a) { printf("c%d ", a); } ~D() { printf("~%d ", a); } }; int two() { return 2; }
struct H { static const S u[2]; static S w[]; static D d[3]; static int sum() { int s = 0; for (auto &x : d) s += x.a; return s; } private: static const int k = 5; static S p[2]; public: static int pv() { return p[0].a + p[1].a; } }; const S H::u[2] = {8, 9}; S H::w[] = {3, S(4), two()}; D H::d[3] = {1, D(two()), k}; S H::p[2] = {k, {6}};
template <class T> struct Q { static T arr[2]; }; template <class T> T Q<T>::arr[2] = {7, 8};
int main() { printf("| %d %d %d %d %d %d %d\n", H::u[1].a, H::w[1].a, H::w[2].a, H::sum(), H::pv(), (int)(sizeof(H::w) / sizeof(S)), Q<S>::arr[1].a); }
