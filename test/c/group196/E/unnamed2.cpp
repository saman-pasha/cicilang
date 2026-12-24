// an unnamed type as a template argument whose member it is: the build ended never (1.6.196)
struct { int a; } top; template<class X> struct W { X x; }; enum { A = 3 } en = A; W<decltype(en)> we; int main() { return sizeof(W<decltype(top)>) + sizeof(we.x) - 8; }
