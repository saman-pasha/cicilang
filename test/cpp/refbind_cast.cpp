/* A REFERENCE'S BINDING (1.6.133): a static cast of an int's lvalue to a double's reference, refused in clang++'s words */
int main() {
    int x = 1;
    double &d = static_cast<double &>(x);
    return (int)d;
}
