// 1.6.214: an object copied by the implicit copy constructor, beside private constructors that a conversion of it fits
class M1 { long c; explicit M1(long x) : c(x) {} M1(const M1 &); public: static M1 *mk(); operator double() const { return 1; } }; int f1(M1 &a) { M1 b = a; return 0; }
class M2 { long c; explicit M2(long x) : c(x) {} public: static M2 mk() { return M2(1); } operator long() const { return 1; } }; struct D2 : M2 { D2(const M2 &m) : M2(m) {} }; int f2(M2 &a) { M2 b = a, c(a), d{a}; D2 e(a); M2 g = e; M2 h(3); return 0; }
class M3 { long c; protected: M3(int); M3(M3 &&); public: M3(const M3 &) = default; }; int f3(M3 &a) { M3 b(a); M3 c = static_cast<M3 &&>(a); return 0; }
int main() { return 0; }
