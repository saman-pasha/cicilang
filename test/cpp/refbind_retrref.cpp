/* A REFERENCE'S BINDING (1.6.133): a reference parameter's lvalue returned for an rvalue reference, refused in clang++'s words */
int &&g(int &x) {
    return x;
}
int main() { int a = 1; return g(a); }
