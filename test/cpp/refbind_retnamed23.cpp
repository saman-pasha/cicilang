/* A REFERENCE'S BINDING (1.6.133): a parameter returned by its name for a reference that is not const, at C++23 an xvalue, refused in clang++'s words */
static int &h(int x) {
    return x;
}
int main() { return h(3); }
