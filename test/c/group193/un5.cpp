extern "C" int printf(const char *, ...);
struct { struct { int a; int f() { return a; } } in, *p; struct In { int b; int g() const { return b * 2; } } arr[2]; } nest = {{44}, &nest.in, {{1}, {2}}}, other = {{5}, nullptr, {{6}, {7}}};
namespace n { static struct { struct { int a; int f() { return a + 1; } } in; } nest = {{4}}; }
int main() { auto c = other; printf("%d %d %d %d %d %d %d\n", nest.in.f(), nest.p->f(), nest.arr[1].g(), other.arr[0].g(), n::nest.in.f(), c.in.f(), 0); { int nest = 3; printf("%d\n", n::nest.in.f() + nest); } }
