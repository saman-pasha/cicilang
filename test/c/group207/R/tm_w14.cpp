extern "C" int printf(const char *, ...);
struct S1 { };
template <class T1> constexpr int v1 = T1::nope1;
template <class T1> constexpr int w1 = v1<T1> + 1;
int k1 = w1<S1>;
int go1() { }
int main() { return 0; }
