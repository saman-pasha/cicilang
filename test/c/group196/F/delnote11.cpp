struct N { N() = delete; N(int) {} };
struct T { T() {} int k; };
struct D { ~D() {} int k; };
struct DD { ~DD() = delete; };
union U1 { N n; int i; };
union U2 { int i; T t; };
union U3 { int i; D d; };
union U4 { DD d; int i; };
union U5 { int i; T t = T(); };
struct S { union { T t; int i; }; int z; };
void a() { U1 u; }
void b() { U2 u; }
void c() { U3 u; }
void d() { U4 u; }
void f() { S s; }
void g() { new U2(); }
void h(U3 *p) { delete p; }
int main() { return 0; }
