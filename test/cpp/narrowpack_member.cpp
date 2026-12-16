template <class... T> struct S { int a; S(T... t) : a{t...} {} };
int main() { S<double> s(1.5); return s.a; }
