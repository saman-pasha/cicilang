// ... defined twice, and with another result
template <class T> struct A; template <> struct A<int> { int f(); int g(); static int k; };
int A<int>::f() { return 1; }
int A<int>::f() { return 2; }
int A<int>::k = 1;
int A<int>::k = 2;
long A<int>::g() { return 1; }
int main() {}
