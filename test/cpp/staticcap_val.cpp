/* A STATIC LOCAL IN A CAPTURE LIST (1.6.132): by copy, refused in clang++'s words */
int main() {
    static int s = 5;
    auto f = [s] { return s + 1; };
    return f();
}
