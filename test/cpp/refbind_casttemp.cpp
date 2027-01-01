/* A REFERENCE'S BINDING (1.6.133): a static cast of a literal to a reference, refused in clang++'s words */
int main() {
    return (int)static_cast<double &>(5);
}
