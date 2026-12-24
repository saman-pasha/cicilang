struct s1 { int a };
struct s2 { int a : 3 };
struct s3 { int f(int) };
struct s4 { s4() };
struct s5 { int f(int) const };
struct s6 { int a; 3 int b; };
struct s7 { int a; -> int b; };
class s8 { public int a; };
struct s9 { int a; int };
struct s10 { x; int g; };
struct s11 { f() { return undecl1; } int g; };
struct s12 { const k = 3; };
struct s13 { int a } x13;
struct s14 { int a; ) int b; };
int last() { return undecl; }
