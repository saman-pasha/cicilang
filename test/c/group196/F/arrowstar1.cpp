extern "C" int printf(const char *, ...);
struct S { int a, b; }; struct P { S *p; int &operator->*(int S::*m) const { return p->*m; } S *operator->() const { return p; } S &operator*() const { return *p; } }; int main() { S s{1, 2}; P q{&s}; q->*&S::b = 5; printf("%d %d %d\n", q->a, (*q).b, q->*&S::a); return 0; }
