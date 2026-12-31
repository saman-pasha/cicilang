extern "C" int printf(const char *, ...);
struct A15_1 { int z1; }; struct C15_1 : A15_1 { operator A15_1 &() { return *this; } operator C15_1 &() { return *this; } operator const A15_1 &() const; operator void(); operator int(); };
struct A2; struct C2 { operator C2(); operator const C2 &(); operator A2(); template <class T2> operator T2(); }; typedef C2 D2; struct E2 { operator D2(); };
struct V3 {}; struct W3 : virtual V3 { operator V3(); operator volatile V3 *(); operator W3 &&() &&; };
int main() { return 0; }
