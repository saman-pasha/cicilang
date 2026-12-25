namespace n { enum Plain { P = 3, Q }; }
struct S1 {
    enum E { P = 30, Q };
    int g(E e) { switch (e) { case P: return 3; } return 0; }
    int h(E e, n::Plain p) { if (e == P) return 2; if (e == Q) return 5; if (p == n::P) return 6; return 0; }
};
int main() { S1 s; return s.g(S1::P) * 100 + s.h(S1::Q, n::P); }
