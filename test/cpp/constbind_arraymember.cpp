struct AA { int a[2]; int n; };
int main() {
    AA aa{{1, 2}, 3};
    const auto [a, n] = aa;
    a[0] = 5;
    return n;
}
