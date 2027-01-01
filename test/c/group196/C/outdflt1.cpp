// A DEFAULT ARGUMENT THAT A MEMBER FUNCTION'S DEFINITION GIVES OUT OF ITS CLASS is in the class's words (1.6.214; [basic.lookup.unqual]/7)
struct A { struct N { int v; }; static int s() { return 4; } enum { e = 3 }; static const int c = 2; int m; int g(int k); int h(N k, int j); int i(int k); int j(int k); A(int k, int j); };
int A::g(int k = s() + sizeof(N)) { return k; }
int A::h(N k = N(), int j = e + c) { return k.v + j; }
A::A(int k, int j = c) : m(k + j) {}
int A::i(int k = m) { return k; }
int A::j(int k = nosuch) { return k; }
int main() { return 0; }
