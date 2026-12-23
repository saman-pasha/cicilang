// the global macros beside a namespace's names
#include <cstdio>
namespace n { void println(int x) { std::printf("n %d\n", x); } void g() { println(3); } namespace in { void h() { println(4); } } inline namespace v1 { void print(int x) { std::printf("v %d\n", x); } } namespace { void format(int x) { std::printf("a %d\n", x); } } void k() { print(5); format(6); } }
namespace m { void f() { println("{}", 5); } } void t() { println("{}", 7); }
int main() { m::f(); n::g(); n::in::h(); n::k(); t(); n::println(9); }
