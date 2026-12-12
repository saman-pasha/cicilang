/* A REFERENCE'S BINDING (1.6.133): a local returned by its name for an rvalue reference, below C++23 an lvalue, refused in clang++'s words */
static int &&k() {
    int x = 1;
    return x;
}
int main() { return k(); }
