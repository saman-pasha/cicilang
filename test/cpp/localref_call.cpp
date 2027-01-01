/* A LOCAL REFERENCE'S INITIALIZER (1.6.132): a call's value, a temporary, refused in clang++'s words */
static long get() { return 3; }
int main() {
    long &r = get();
    return (int)r;
}
