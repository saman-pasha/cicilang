/* A LOCAL REFERENCE'S INITIALIZER (1.6.132): an lvalue of another type, refused in clang++'s words */
int main() {
    int i = 1;
    double &d = i;
    return (int)d;
}
