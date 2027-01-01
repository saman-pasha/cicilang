/* A REFERENCE'S BINDING (1.6.133): a derived class's lvalue through a pointer for its base's rvalue reference, refused in clang++'s words */
struct S { int v; };
struct D : S { int w; };
int main() {
    D d; d.v = 1;
    D *p = &d;
    S &&r = *p;
    return r.v;
}
