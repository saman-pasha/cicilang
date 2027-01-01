struct Out { template <class T> struct In { int n; int h() { return n; } }; template <class T> struct Jn { int n; int h() { return 2 * n; } }; };
int in_h(Out::In<int> *) asm("_ZN3Out2InIiE1hEv"); int jn_h(Out::Jn<int> *) asm("_ZN3Out2JnIiE1hEv"); int main() { Out::In<int> a{3}; Out::Jn<int> b{4}; return a.h() + b.h() + in_h(&a) * 10 + jn_h(&b) * 100 - 700; }
