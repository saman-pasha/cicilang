// AN RVALUE IN A PACK OF REFERENCES (1.6.219)
template <class... Ts> int v(Ts &...xs) { return 1; }
struct S { template <class... Ts> int m(Ts &...xs) { return 1; } template <class... Ts> S(int, Ts &...xs) {} };
template <class T, class... Ts> int w(T a, Ts &...xs) { return 1; }
int main() { int i = 0; S s(1, i); s.m(1); s.m(i, 2); S t(1, 2); return v(1) + v(i, 2) + w(1, 2) + w(1, i); }
