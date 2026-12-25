struct X { X() = delete; X(int) {} };
struct A { A() = default; X x; };
struct B { B() = default; const int k; };
struct C { C() = default; int &r; C(const C &) = default; C &operator=(const C &) = default; };
struct F { ~F() = delete; };
struct G { G() = default; ~G() = default; F f; };
struct H { H() = default; H(const H &) = default; int k; };
struct I : X { I() = default; I(const I &) = default; };
template <class T> struct J { J() = default; T t; };
struct K { K(); K(const K &) = default; K(K &&) = delete; };
struct L { L() = default; L(L &&) = default; K k; };
struct M { M &operator=(M &&) = default; const int z = 1; };
struct N { N(); X x{1}; }; N::N() = default;
namespace n { class P { public: P() = default; private: const long q; }; }
int main() { return 0; }
