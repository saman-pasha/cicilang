/* A REFERENCE'S INITIALIZER (1.6.132): an lvalue of its own type for an rvalue reference, refused in clang++'s words */
int main() {
    int x = 1;
    int &&e = x;
    return e;
}
