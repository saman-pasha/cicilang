typedef int &IR; typedef const int &CR; using RR = int &&; int a = 1; template<class T> struct S { typedef T &R; typedef T V; const V v; };
const IR b = a;
int f(const IR p, volatile IR q);
const IR g();
struct M { const IR r; M() : r(a) {} const CR h() const; void k(const RR x); };
int main() { const IR c = a; static const IR d = a; const volatile IR e = a;
 auto l = [](const IR z) { return z; };
 (void)(const IR)a; (void)static_cast<const IR>(a); IR const t = a;
 typedef const IR X; X y = a; using Z = const IR; const int IR2 = 3; IR t2 = a; const int IRx = 4; { const int IR = 5; (void)IR; }
 return sizeof(const IR); }
