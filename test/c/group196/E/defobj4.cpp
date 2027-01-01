extern "C" int printf(const char *, ...);
struct A { struct B { int a; int f() { return a; } } in; } nest = { { 4 } };
namespace n { struct A { struct B { int a; int g() { return a * 3; } } in; } nest = { { 5 } }; int h() { return nest.in.g(); } }
int main() {  printf("%d %d %d\n", n::nest.in.g(), n::h(), nest.in.f()); }
