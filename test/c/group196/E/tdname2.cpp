extern "C" int printf(const char *, ...);
namespace ns { struct S { int v; }; int tw(int k) { return k * 2; } } typedef ns::S tw;
int main() { int (&a)(int) = ns::tw; auto *p = ns::tw; tw x{3}; tw y = {4}; tw z = tw{x.v + y.v}; printf("%d %d %d\n", a(2), p(3), z.v); }
