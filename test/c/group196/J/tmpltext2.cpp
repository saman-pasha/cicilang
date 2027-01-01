// the errors of a class template's member function that nothing asks, one a statement and several a function (1.6.214)
struct S { int a; int b[3]; double c; S *next; };
enum E { A, B };
enum class EC { X, Y };
void g(int); int h(int, int); double fd(double); char *fs(char *); S fr(int); void fp(int *); void fcp(const char *);
class K { int m; protected: int pr; public: int pub; const int ci = 0; void f(); int cf() const; static int st; static void sf(int); K(int); K(const K &); ~K(); K &operator=(const K &); K operator+(const K &) const; bool operator==(const K &) const; int operator[](int); void o(int); void o(char *); };
struct Ab { virtual void v() = 0; void nv(); }; struct De : Ab { void v() override; }; struct Dp : private S { };
int gi; const int gc = 3; extern double gd; void ov(int, int); void ov(double *); template <class T> T tf(T a, T b); template <class T> struct Tp { T v; T get() { return v; } };
typedef int I; typedef struct { int x; } Pt; union U { int i; float f; };
template <class T> struct Text { T mm;
  int f0(int n, int *p, const int c, S s, S *q, double d, char *str, E e, const char *cs, int (&arr)[3], K k, K *pk, const K &ck) {
    { zq = 1; }
    { n = zq; }
    { g(zq); }
    { zf(1); }
    return 0; }
  int f4(int n, int *p, const int c, S s, S *q, double d, char *str, E e, const char *cs, int (&arr)[3], K k, K *pk, const K &ck) {
    { n = zf(n) + 1; }
    { int x = zq; }
    { int *x = 3; }
    { char x[2] = "abc"; }
    return 0; }
  int f8(int n, int *p, const int c, S s, S *q, double d, char *str, E e, const char *cs, int (&arr)[3], K k, K *pk, const K &ck) {
    { int x[] = {1, "a"}; }
    { S x = {1, 2, 3, 4, 5, 6, 7, 8}; }
    { S x = {.zz = 1}; }
    { S x{1, {2, "a"}}; }
    return 0; }
  int f12(int n, int *p, const int c, S s, S *q, double d, char *str, E e, const char *cs, int (&arr)[3], K k, K *pk, const K &ck) {
    { const int x; }
    { *cs = 'a'; }
    { p = d; }
    { p = &c; }
    return 0; }
  int f16(int n, int *p, const int c, S s, S *q, double d, char *str, E e, const char *cs, int (&arr)[3], K k, K *pk, const K &ck) {
    { s = n; }
    { q->zz = 1; }
    { p->a = 1; }
    { s.b = p; }
    return 0; }
  int f20(int n, int *p, const int c, S s, S *q, double d, char *str, E e, const char *cs, int (&arr)[3], K k, K *pk, const K &ck) {
    { arr = p; }
    { &n = p; }
    { p = &3; }
    { p[p] = 1; }
    return 0; }
  int f24(int n, int *p, const int c, S s, S *q, double d, char *str, E e, const char *cs, int (&arr)[3], K k, K *pk, const K &ck) {
    { s[0] = 1; }
    { n = g(1); }
    { n = fr(1); }
    { h(1, 2) = 3; }
    return 0; }
  int f28(int n, int *p, const int c, S s, S *q, double d, char *str, E e, const char *cs, int (&arr)[3], K k, K *pk, const K &ck) {
    { 3 = n; }
    { "a" = str; }
    { n = ~d; }
    { n = ~p; }
    return 0; }
  int f32(int n, int *p, const int c, S s, S *q, double d, char *str, E e, const char *cs, int (&arr)[3], K k, K *pk, const K &ck) {
    { n = -p; }
    { n = !s; }
    { n = s && 1; }
    { switch (d) { case 1: ; } }
    return 0; }
  int f36(int n, int *p, const int c, S s, S *q, double d, char *str, E e, const char *cs, int (&arr)[3], K k, K *pk, const K &ck) {
    { switch (p) { case 1: ; } }
    { switch (s) { case 1: ; } }
    { switch (n) { case n: ; } }
    { switch (n) { case 1.5: ; } }
    return 0; }
};
