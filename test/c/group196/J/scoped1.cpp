// a scoped enumeration for a number, in clang++'s words
enum class EC { A, B }; enum class Eb : bool { N, Y }; namespace n { enum class Q { Z }; }
int g(int); void h(double, int); struct S { int a; double d; S() : a(EC::A), d(1) {} int m = EC::B; }; struct P { int a; bool b; };
int f1(EC e) { int a = EC::A; int b = e; int c(EC::B); int d{EC::A}; a = e; a = EC::B; double x = e; bool y = e; long l = n::Q::Z; g(e); g(EC::A); h(e, 1); a += e; int arr[2] = {EC::A, 2}; P p = {e, true}; static int st = EC::A; const int k = EC::A; a = b ? e : EC::A; return EC::A; }
int f2(EC e) { return e; }
double f3() { return n::Q::Z; }
int gi = EC::A; int ga[2] = {EC::B};
unsigned f4(EC e) { switch (e) { case EC::A: return static_cast<unsigned>(e); case EC::B: return (int)e; } return int(e) + (e == EC::A) + (e < EC::B); }
