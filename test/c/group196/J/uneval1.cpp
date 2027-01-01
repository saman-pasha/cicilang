// a name that nothing declares in an operand that is not evaluated, a noexcept-specifier and an init-capture
int g1(int) noexcept(nosuch1);
int g2() { return noexcept(nosuch2); }
int g4() { auto l = [&x = nosuch4] { return 1; }; return l(); }
int g5() { return sizeof(nosuch5); }
int g6() { decltype(nosuch6) x; return 1; }
int g3() { auto l = [x = nosuch3] { return 1; }; return l(); }
template<class T> struct M { int m3() { return noexcept(nosuch8); } int m4() { auto l = [x = nosuch9] { return 1; }; return l(); } };
