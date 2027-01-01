/* A REFERENCE'S BINDING (1.6.133): a class's prvalue for a non-const lvalue reference to its class, refused in clang++'s words */
struct S { int v; };
int main() {
    S &a = S();
    return a.v;
}
