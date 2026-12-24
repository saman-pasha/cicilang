namespace N { enum { up, down }; enum Dir { l, r };
  Dir f() { Dir d = up; return d; }
  int *g() { return down; }
  struct S { enum { in }; Dir k() { return in; } }; }
namespace N { namespace M { enum { deep }; void f() { Dir d = deep; } } }
namespace { enum { hid }; enum Way { w }; void f() { Way d = hid; } enum class K { x }; struct Q { int a; }; }
namespace n { namespace { struct Q2 { int a; }; } }
struct S { enum { in }; enum Dir { l }; Dir d; Dir k() { return in; } void m() { d = in; } };
namespace T { typedef enum { tu } Td; enum Dir4 { l }; void f() { Dir4 d = tu; } }
enum Dir2 { a2 }; void b() { enum { bu }; Dir2 d = bu; }
void v1() { Q q; int *p = q; }
void v2() { K k = 3; }
void v3() { int *r = K::x; }
void v4() { n::Q2 q; int i = q; }
int main() { return 0; }
