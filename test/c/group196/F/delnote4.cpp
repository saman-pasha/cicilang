struct M1 { M1();
M1(M1 &&); };
struct M2 { M2();
M2 &operator=(M2 &&); };
struct Nc { Nc(); Nc(const Nc &) = delete; Nc &operator=(const Nc &) = delete; };
struct F1 {
Nc n; int k; };
struct B1
: Nc { int k; };
struct R1 {
int &r;
const int c; };
struct Dd { ~Dd() = delete; };
struct F2 {
Dd d; };
struct Nd { Nd(int); };
struct F3 {
Nd n; };
struct F4 {
int &r; };
struct F5 {
const int c; };
struct F6 : F1 {
int z; };
void a(M1 &m) { M1 x(m); }
void a2(M1 &m, M1 &n) { m = n; }
void b(M2 &m) { M2 x(m); }
void b2(M2 &m, M2 &n) { m = n; }
void c(F1 &m) { F1 x(m); }
void c2(F1 &m, F1 &n) { m = n; }
void d(B1 &m) { B1 x(m); }
void e(R1 &m, R1 &n) { m = n; }
void f() { F2 x; }
void g() { F3 x; }
void h() { F4 x; }
void i() { F5 x; }
void j(F6 &m) { F6 x(m); }
void k(F5 &m, F5 &n) { m = n; }
