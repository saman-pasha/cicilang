// a block's extern object and function, members of the innermost enclosing namespace ([basic.link]/7) (1.6.171): each function is declared or defined once and used once, so that the unit names its symbol;
// test/symnet.sh lists the symbols of the unit, which the driver gate holds to clang++'s, test/cpp/symnet.syms
int f1() { extern int other1; return other1; }
namespace n { int f5() { extern int other_n; return other_n; } namespace m { int f6() { extern int other_m; return other_m; } } struct S { int k() { extern int other_s; return other_s; } }; }
namespace n { int f7() { extern int other_f(int); extern int other_arr[]; return other_f(other_arr[1]); } }
int main() { n::S s; return f1() + n::f5() + n::m::f6() + s.k() + n::f7(); }
