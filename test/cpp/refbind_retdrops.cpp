/* A REFERENCE'S BINDING (1.6.133): a const object returned for a reference that is not const, refused in clang++'s words */
static const int ci = 3;
int &k() {
    return ci;
}
int main() { return k(); }
