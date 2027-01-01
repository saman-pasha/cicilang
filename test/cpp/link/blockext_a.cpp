// a block's extern declarations in C++ (1.6.171; [basic.link]/7: "the function or object is a member of the innermost enclosing
// namespace"): each names an object or a function that blockext_b.cpp defines -- at file scope, in a namespace, an array of no
// bound, one whose address is taken -- and one that this unit defines before and after its use. The driver gate builds the two
// units by one command and by two, and with the second unit built by clang++
extern "C" int printf(const char *, ...);
int defined_here = 7;
int f1() { extern int other1; return other1; }
int f2() { extern int other2; (void)other2; return 0; }
int f3() { extern int other_arr[]; return other_arr[1]; }
int f4() { extern int other1; int *p = &other1; return *p; }
namespace n { int f5() { extern int other_n; return other_n; } namespace m { int f5m() { extern int other_m; extern int other_mf(int); return other_mf(other_m); } } }
int f6() { extern int other_fn(int); return other_fn(3); }
int f7() { extern int defined_here; { extern int later_obj; return defined_here + later_obj; } }
int later_obj = 5;
namespace n { int f8() { extern int in_n; return in_n; } int in_n = 9; }
int main() { printf("%d %d %d %d %d %d %d %d %d\n", f1(), f2(), f3(), f4(), n::f5(), n::m::f5m(), f6(), f7(), n::f8()); return 0; }
