/* A REFERENCE'S BINDING (1.6.133): a literal returned for a non-const lvalue reference, refused in clang++'s words */
int &f() {
    return 5;
}
int main() { return f(); }
