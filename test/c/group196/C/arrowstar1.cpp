struct P { int x; int get(int k) const { return x * k; } };
struct Q1 { P *p; template <class T> T &operator->*(T P::*m) const { return p->*m; } };
struct Q2 { P *p; auto operator->*(int (P::*f)(int) const) const { return [q = p, f](int k) { return (q->*f)(k); }; } };
struct Q3 { P *p; P *operator->() const { return p; } template <class T> T &operator->*(T P::*m) const { return p->*m; } auto operator->*(int (P::*f)(int) const) const { return [q = p, f](int k) { return (q->*f)(k); }; } };
int main() { P p{5}; Q1 a{&p}; a->*&P::x = 6; Q2 b{&p}; int r = (b->*&P::get)(7); Q3 c{&p}; c->*&P::x += 1; return r + (c->*&P::get)(2) + p.x - 63; }
