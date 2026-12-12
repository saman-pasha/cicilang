/* A REFERENCE'S INITIALIZER (1.6.132): an int's lvalue for a class's reference, refused in clang++'s words */
struct S { int v; };
int main() {
    int x = 1;
    S &r = x;
    return r.v;
}
