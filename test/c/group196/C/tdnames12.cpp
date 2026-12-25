// 1.6.214: a typedef of a tag that holds a class with a member function
// a class with a member function inside an unnamed union, or a typedef's unnamed record (1.6.196)
#include <cstdio>
typedef struct T { struct { int a; int f() { return a; } } in; int z; } T; typedef union U { struct { int a; int f() { return a + 1; } } in; long l; } U, *PU;
struct W { union { struct { int a; int f() { return a + 2; } } in; long l; }; int g() { return in.f(); } };
int main() { T t = {{7}, 1}; U u; PU p = &u; u.in.a = 5; W w; w.in.a = 1; typedef struct { struct { int b; int g() { return b * 2; } } in; } L; L l = {{4}}; std::printf("%d %d %d %d %d %d\n", t.in.f(), p->in.f(), w.in.f(), w.g(), l.in.g(), (int) (sizeof(T) + sizeof(U))); }
