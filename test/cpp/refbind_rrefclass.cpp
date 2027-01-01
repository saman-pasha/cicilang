/* A REFERENCE'S BINDING (1.6.133): a class's lvalue for an rvalue reference to its class, refused in clang++'s words */
struct S { int v; };
int main() {
    S s = { 1 };
    S &&r = s;
    return r.v;
}
