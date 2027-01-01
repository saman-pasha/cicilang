#define A(x) x
template <class T, class U> struct P { };
int main() { A(P<int, int>) p; return 0; }
