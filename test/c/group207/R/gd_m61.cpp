static const int b[3] = {1, 2, 3}; const int *const p = b; constexpr int k = p[1]; int main() { return k; }
