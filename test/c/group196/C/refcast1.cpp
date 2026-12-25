// 1.6.214: a member of a cast to a reference to the object's own type is the object's
struct P { int v; int a[2]; }; P gp;
int main() { P l{1, {2, 3}}; int *a = &static_cast<P &>(l).v, *b = &((P &)gp).v, *c = &static_cast<P &>(l).a[1], *d = static_cast<P &>(l).a; const int *e = &static_cast<const P &>(l).v, *f = &const_cast<P &>(l).a[0]; return *a + *b + *c + *d + *f - 8; }
