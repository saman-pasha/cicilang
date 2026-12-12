/* A REFERENCE'S BINDING (1.6.133): an int's lvalue returned for a double's reference, refused in clang++'s words */
static int gi;
double &h() {
    return gi;
}
int main() { return (int)h(); }
