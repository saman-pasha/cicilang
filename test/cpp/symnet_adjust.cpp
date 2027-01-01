// a parameter's adjusted type -- a top-level const or volatile dropped, an array and a function their pointers, through a typedef too, in a free function, a template, a method, a constructor and an operator (1.6.171): each function is declared or defined once and used once, so that the unit names its symbol;
// test/symnet.sh lists the symbols of the unit, which the driver gate holds to clang++'s, test/cpp/symnet.syms
struct S { int a; }; typedef const int CI; typedef int A3[3]; typedef int FT(int); typedef const S CS; typedef S *const SPC; typedef int *IP; typedef const IP CIP;
int d1(int); int d1(const int x) { return x; }
int d2(int *p); int d2(int *const p) { return *p; }
int d3(int a[]); int d3(int *a) { return a[0]; }
int d4(CI, A3, FT, CS, SPC, CIP);
int d5(int g(int), int (*h)(int));
int d6(const S, volatile S *, S *volatile, const S &, const volatile int);
int d7(char *argv[], const char *const names[], int m[][4]);
template<class T> int t1(const T, T *const, T[3]) { return 0; }
struct M { int m1(const int, int[2]) const; static int m2(const char *const); M(const int); int operator+(const M) const; };
namespace n { int e1(const long, const S *const, CI[2]); }
int main() { int i = 0; int a[3]; char **av = nullptr; const char *const *nm = nullptr; int (*m4)[4] = nullptr; S s{}; M mm(1); return d1(1) + d2(&i) + d3(a) + d4(1, a, nullptr, s, &s, &i) + d5(nullptr, nullptr) + d6(s, &s, &s, s, 1) + d7(av, nm, m4) + t1(1, &i, a) + t1(s, &s, &s) + mm.m1(1, a) + M::m2("") + (mm + mm) + n::e1(1, &s, a); }
