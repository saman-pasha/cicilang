// member functions of one name chosen by a target whose result is theirs (1.6.214)
extern "C" int printf(const char *, ...);
typedef int I; struct R; struct S { typedef long L; int m(int) { return 1; } L m(long) { return 2; } I k(int) const { return 3; } long k(int) { return 4; } S &n() { return *this; } const S &n() const { return *this; } auto z(int) { return 5; } auto z(long) { return 6L; } R *r(int); R *r(long); };
struct R { int q; }; R gr{8}; R *S::r(int) { return &gr; } R *S::r(long) { return nullptr; } struct D : S {};
template <class T> struct V { T get(int) { return T(9); } T get(long) { return T(); } };
int main() { int (S::*a)(int) = &S::m; long (S::*b)(long) = &S::m; int (S::*c)(int) const = &S::k; long (S::*d)(int) = &S::k; S &(S::*e)() = &S::n; const S &(S::*f)() const = &S::n; int (S::*g)(int) = &S::z; long (S::*h)(long) = &S::z; R *(S::*i)(int) = &S::r; int (D::*j)(int) = &S::m; double (V<double>::*k)(int) = &V<double>::get;
  S s; D dd; V<double> v; printf("%d %ld %d %ld %d %d %ld %d %d %.1f\n", (s.*a)(1), (s.*b)(1), (s.*c)(1), (s.*d)(1), &(s.*e)() == &s && &(s.*f)() == &s, (s.*g)(1), (s.*h)(1), (s.*i)(1)->q, (dd.*j)(1), (v.*k)(1)); }
