/* A REFERENCE'S BINDING (1.6.133): a function's class value for a non-const lvalue reference, refused in clang++'s words */
struct S { int v; };
static S make() { S s = { 3 }; return s; }
int main() {
    S &c = make();
    return c.v;
}
