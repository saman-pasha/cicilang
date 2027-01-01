// ... AND ONE THAT NAMES THE MEMBER IN ITS CAPTURE LIST (1.6.132): refused in clang++'s words. It built
int main() {
    union { int i; unsigned char b[4]; };
    i = 5;
    auto f = [&i] { return i + 1; };
    return f();
}
