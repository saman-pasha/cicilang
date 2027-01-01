extern "C" int printf(const char *, ...);
struct Nd { int v; Nd *n; Nd(int x, Nd *y) : v(x), n(y) {} };
static Nd *head; Nd *top() { return head; } Nd *pop() { Nd *q = top(); if (q) head = q->n; return q; }
int main() { Nd *p = pop(); printf("%d\n", p == nullptr); delete p; return 0; }
