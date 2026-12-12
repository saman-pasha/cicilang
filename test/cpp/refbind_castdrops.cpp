/* A REFERENCE'S BINDING (1.6.133): a static cast of a const object to a reference that is not const, refused in clang++'s words */
int main() {
    const int ci = 1;
    int &r = static_cast<int &>(ci);
    return r;
}
