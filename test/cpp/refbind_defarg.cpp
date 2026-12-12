/* A REFERENCE'S BINDING (1.6.133): a literal as the default argument of a reference parameter that is not const, refused in clang++'s words */
static int f(int &x = 5) { return x; }
int main() { return f(); }
