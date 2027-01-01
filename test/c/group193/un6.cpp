extern "C" int printf(const char *, ...);
struct { int a; int f() { return a; } } o0 = {4}; namespace n { static struct { int a; int f() { return a + 1; } } o0 = {4}; } int c0() { printf("%d %d\n", o0.f(), n::o0.f());  return 0; }
struct { struct { int a; int f() { return a; } } in; int g() { return 1; } } o1 = {{4}}; namespace n { static struct { struct { int a; int f() { return a + 1; } } in; int g() { return 2; } } o1 = {{4}}; } int c1() { printf("%d %d %d\n", o1.in.f(), n::o1.in.f(), n::o1.g());  return 0; }
struct { struct { int a; int f() { return a; } } in; } o2 = {{4}}; namespace n { static struct { struct { int a; int f() { return a + 1; } } in; } o2 = {{4}}; } int c2() { printf("%d %d\n", o2.in.f(), n::o2.in.f());  return 0; }
union { int a; int f() { return a; } } o3 = {4}; namespace n { static union { int a; int f() { return a + 1; } } o3 = {4}; } namespace m { static union { int a; int f() { return a + 2; } } o3 = {4}; } int c3() { printf("%d %d %d\n", o3.f(), n::o3.f(), m::o3.f());  return 0; }
int main() { c0(); c1(); c2(); c3(); }
