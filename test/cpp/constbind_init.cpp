struct P { int a; int b; };
P make() { return P{7, 8}; }
int main() {
    P np{1, 2}; const P cp{3, 4}; int arr[2] = {5, 6}; P ps[2] = {{1, 2}, {3, 4}};
    if (const auto [u, v] = np; u) { v = 3; } return cp.a + arr[0] + ps[0].a + make().a;
}
