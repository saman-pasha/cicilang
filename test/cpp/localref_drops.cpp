/* A LOCAL REFERENCE'S INITIALIZER (1.6.132): a const lvalue for a reference that is not const, refused in clang++'s words */
int main() {
    const int ci = 2;
    int &r = ci;
    return r;
}
