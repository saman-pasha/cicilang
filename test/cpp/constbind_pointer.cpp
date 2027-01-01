struct PP { int *p; int n; };
int main() {
    int v = 1;
    PP pp{&v, 2};
    const auto [p, n] = pp;
    p = nullptr;
    return n;
}
