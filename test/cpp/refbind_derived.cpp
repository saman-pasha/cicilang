/* A REFERENCE'S BINDING (1.6.133): a derived class's prvalue for its base's non-const lvalue reference, refused in clang++'s words */
struct S { int v; };
struct D : S { int w; };
int main() {
    S &d = D();
    return d.v;
}
