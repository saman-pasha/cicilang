int gi = 3; struct R { int *r; int k; }; constexpr R r = {&gi, 4}; constexpr int k = r.k;
int main() { return k - 4; }
