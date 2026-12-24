struct S { int n; friend int fr(S) { return 1; } friend int gr(const S &) { return 2; } struct In { friend int fr(In) { return 3; } }; };
template <class T> struct B { T t; S s; friend int fr(B) { return 4; } B *p() { return this; } };
int a1(S s) { return fr(s) + gr(s); }
int a2(B<int> b, B<char> *p, S::In i) { return fr(b) * 10 + fr(*p) + fr(b.s) + fr(*b.p()) + fr(i) + fr(S{}); }
int fr(double) { return 100; } int gr(int) { return 7; }
int main() { S s; B<int> b; B<char> c; return a1(s) + a2(b, &c, {}); }
