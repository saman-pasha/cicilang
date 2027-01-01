extern "C" int printf(const char *, ...);
struct T { int a; } g1 = { 6 };
namespace n { struct T { long b; } t = { 77 }; decltype(t) t3 = t; T t4 = t; }
int main() { printf("%ld %ld %ld\n", n::t.b, n::t3.b, n::t4.b); }
