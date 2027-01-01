struct In { int w; In(int x) : w(x * 100) {} };
struct G { struct In { int w; In(int x) : w(x) {} In(int a, int b) : w(a * b) {} }; struct L : In { using In::In; }; };
int main() { G::L l(3), m(4, 5); return l.w + m.w; }
