// NULL through a comma and in a conditional's arms (1.6.214)
#include <cstddef>
int a; long l;
void f() { a = (1, NULL); }
void g() { a = l ? NULL : 1; }
void h() { a = l ? 1 : NULL; }
void i() { l = l ? NULL : 1; l = l ? NULL : 1.5; double d = l ? NULL : 1.5; d = l ? NULL : 1; }
void j() { a = (l, NULL); a = ((NULL)); }
