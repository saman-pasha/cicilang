namespace a {
int f() { return 1; }
namespace { int q = 2; }
}
extern "C" { int e1() { return 3; } }
extern "C" int e3() { return 4; }
inline namespace c { int m = 5; }
int main() { return a::f() + a::q + e1() + e3() + m; }
