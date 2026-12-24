extern "C" int printf(const char *, ...);
namespace ns { struct S { int v; }; int twice(int k) { return k * 2; } }
typedef ns::S twice;
twice other(int k) { return twice { k + 1 }; }
int main() { int(& tw)(int) = ns::twice; auto & h = ns::twice; twice(& ot)(int) = ::other; printf("%d %d %d\n", tw(2), h(3), ot(4).v); }
