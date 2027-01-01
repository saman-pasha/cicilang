/* A REFERENCE'S BINDING (1.6.133): an init-capture by reference of a literal, refused in clang++'s words */
int main() {
    auto f = [&r = 5] { return r; };
    return f();
}
