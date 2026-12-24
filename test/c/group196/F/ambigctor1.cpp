struct W { W(long) {} W(unsigned long) {} W(int, long) {} W(long, int) {} };
struct V { V(int) {} V(int &) {} int operator()(long) { return 1; } int operator()(unsigned long) { return 1; } int operator[](long) { return 1; } int operator[](unsigned long) { return 1; } };
struct H { W w; H() : w(3) {} };
struct K : W { K() : W(1, 2) {} };
W mk() { return 3; }
void take(W);
int main() { W w(3); W x = 4; W y{5}; W z(1, 2); int i = 0; V v(i); v(3); v[3]; new W(3); W(6); (void)(W)7; take(8); return 0; }
