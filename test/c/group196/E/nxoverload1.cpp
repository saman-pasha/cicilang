struct D { ~D(); };
int f(int) noexcept; int f(double);
namespace n { int g(char) noexcept; int g(long); int k(int); }
struct S { int v; }; int m(S) noexcept; int m(int); int one(int) noexcept;
int a1() { D d; return f(1); }
int a2() { D d; return f(1.0); }
int a3() { D d; return n::g('c') + n::g(3L); }
int a4() { D d; S s{2}; return m(s) + m(4) + one(2); }
