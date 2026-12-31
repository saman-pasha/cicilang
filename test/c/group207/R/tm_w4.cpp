extern "C" int printf(const char *, ...);
struct S1 { };
template <class T1> int v1 = T1::nope1;
template <class T1> int w1 = v1<T1> + 1;
template <class T1> int f1() { return w1<T1>; }
int go1() { return f1<S1>(); }
template <class T2> T2 v2 = "abc";
template <class T2> struct A2 { int k2 = v2<T2>; };
int go2() { return v2<int>; }
int main() { return 0; }
