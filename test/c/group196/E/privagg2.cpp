class P { int a; public: int b; int g() const { return a; } };
struct W { P p{}; int q = 1; };
int main() { W w{}; return w.p.g(); }
