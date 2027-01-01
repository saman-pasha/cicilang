class Outer { int q; public: struct In; Outer() : q(7) {} };
struct Outer::In { Outer o; int v() { return o.q; } };
int main() { Outer::In i; return i.v() - 7; }
