/* A REFERENCE'S BINDING (1.6.133): a const parameter for a member reference that is not const, refused in clang++'s words */
struct A {
    int &r;
    A(const int &c) : r(c) {}
};
int main() { int x = 1; A a(x); return a.r; }
