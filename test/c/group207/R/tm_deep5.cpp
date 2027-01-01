template <int N> constexpr int v = v<N + 1>;
int main() { return v<0>; }
