/* A REFERENCE'S BINDING (1.6.133): a class's braced temporary for a non-const lvalue reference, refused in clang++'s words */
struct S { int v; };
int main() {
    S &b = S{1};
    return b.v;
}
