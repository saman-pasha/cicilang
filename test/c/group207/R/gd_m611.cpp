static int b[3] = {1, 2, 3}; const int *const p = b; int main() { return p[1] - 2; } constexpr int k = p[1];
