/* A REFERENCE'S BINDING (1.6.133): an int's lvalue for a member reference to a double, refused in clang++'s words */
struct A {
    double &r;
    A(int &c) : r(c) {}
};
int main() { int x = 1; A a(x); return (int)a.r; }
