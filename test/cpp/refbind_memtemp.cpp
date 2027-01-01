/* A REFERENCE'S BINDING (1.6.133): a literal for a member reference that is not const, refused in clang++'s words */
struct A {
    int &r;
    A() : r(4) {}
};
int main() { A a; return a.r; }
