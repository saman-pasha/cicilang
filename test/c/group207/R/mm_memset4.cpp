struct S { int s; S(int x) : s(x) {} }; enum class EC { a }; typedef decltype(nullptr) np_t; struct K8 { int f8(np_t); int f8(...); static int f11(const void *);
 static int f11(int &&);
 template <class T> int operator+(T &);
 int operator+(long long);
 int g(S *); int g(int, int); };
int main() { K8 k; S s(1);
 k.f8(s);
 K8::f11(EC::a);
 k + 1L;
 k.g({&s});
 k.g({nullptr});
}
