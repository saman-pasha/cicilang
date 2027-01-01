struct P { int a; int b; };
P make() { return P{1, 2}; }
int main() {
    auto &[a, b] = make();
    return a + b;
}
