int t = 9; constexpr int four() { return 4; }
int main() { enum { t = four(), u = 8 / (t - 4) }; return u; }
