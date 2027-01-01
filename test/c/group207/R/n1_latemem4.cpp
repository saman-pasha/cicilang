struct B2 { static constexpr int f() { return 1; } int g() { static_assert(f() == 1); return 2; } };
struct B4 { static constexpr int f() { return 1; } int g() { constexpr int k = f(); int a[f()]; switch (k) { case f(): ; } return k + sizeof a; } };
int main() { return 0; }
