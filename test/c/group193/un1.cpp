extern "C" int printf(const char *, ...);
struct { int a; int get() { return a + 1; } } ob;
namespace n { struct { int a = 4; int get() { return a + 1; } } ob2, *pp = &ob2; class { int z = 6; public: int g() const { return z; } } cl; }
static struct { int v[2]; int sum() const { return v[0] + v[1]; } } arr[2] = {{{1, 2}}, {{3, 4}}}; struct { int a; int get() { return a + 2; } } ob4 = {5};
struct { int a, b; } plain = {1, 2}; union { int i; float f; int g() { return i; } } un;
int f(int ob) { return ob; }
int main() { ob.a = 3; un.i = 12; printf("%d %d %d %d %d\n", ob.get(), n::ob2.get(), n::pp->get(), n::cl.g(), arr[1].sum()); printf("%d %d %d %d %d\n", ob4.get(), plain.b, un.g(), 42, f(9)); struct { int a; int get() { return a; } } ob; ob.a = 8; auto c = n::ob2; c.a = 1; printf("%d %d\n", ob.get(), c.get()); }
