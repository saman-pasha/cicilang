/* A STATIC LOCAL IN A CAPTURE LIST (1.6.132): by reference, beside a local that is captured, refused in clang++'s words */
int main() {
    int a = 1;
    static const int K = 5;
    auto f = [a,
              &K] { return a + K; };
    return f();
}
