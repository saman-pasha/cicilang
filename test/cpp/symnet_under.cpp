// the program's functions whose names begin with underscores take their Itanium names, as clang++ gives them (1.6.172)
int __helper(int x) { return x + 1; }
namespace n { int __deep(int x) { return x * 2; } int __two(int, int); }
struct S { int __m(int x) { return x - 1; } static int __s(int x) { return x; } };
int _Under(int x) { return x; }
int __decl(long);
template <class T> T __tmpl(T x) { return x; }
int use() { S s; return __helper(1) + n::__deep(2) + s.__m(3) + S::__s(4) + _Under(5) + __decl(6) + n::__two(1, 2) + __tmpl(7) + __tmpl(2.5) > 0; }
