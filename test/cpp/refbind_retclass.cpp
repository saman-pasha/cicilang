/* A REFERENCE'S BINDING (1.6.133): a class's prvalue returned for a non-const lvalue reference, refused in clang++'s words */
struct S { int v; };
S &m() {
    return S();
}
int main() { return m().v; }
