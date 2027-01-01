// the program's own C++ functions by clang++'s Itanium names (1.6.140): names_helper.cpp, built by clang++, and
// names_main.cpp, built by cicilang++, call each other's overloads, a namespace's functions and a class's methods --
// static, const and plain --, with no extern "C"; a method of each ref-qualifier, `&' and `&&', each way (1.6.146)
int twice(int x);
double twice(double x);
namespace geo { int area(int w, int h); long perim(long w, long h); namespace in { int depth(); } }
struct Acc { int n; int add(int k); int get() const; static int made(int a, int b); int lv() &; int rv() &&; };
int triple(int x);
int helper_calls(int x);
int helper_refs(int x);
// overloads of other results that the main unit declares alone: each its own declaration and its own type
struct Box { int v; }; struct Pt { double d; };
Box &pick(int i);
Pt pick(double d);
