// 1.6.214: a friend's deduced result, deduced under the function's own name
class Q { long v_{}; public: explicit Q(long v) : v_(v) {} friend auto cmp(Q a, Q b) { return a.v_ < b.v_ ? 1 : 0; } }; int main() { Q a(4), b(5); return cmp(a, b) - 1; }
