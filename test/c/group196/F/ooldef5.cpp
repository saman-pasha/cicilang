union U { int i; double d; U() {} U(const U &); };
U::U(const U &) = default;
union V { int i; double d; V() {} V(const V &) = default; ~V() {} };
struct S { S() {} S(const S &) {} ~S() {} int k; };
int main() { U u; u.i = 4; U v = u; V a, b = a; return v.i - 4; }
