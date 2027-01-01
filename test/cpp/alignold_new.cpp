/* an over-aligned new and its delete below macOS 10.13, in clang++'s words (1.6.164; the driver gate) */
struct alignas(64) Big { int x; };
int main() {
    Big *b = new Big;
    delete b;
    Big *a = new Big[3];
    delete[] a;
    return 0;
}
