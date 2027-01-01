// the declarations that no block has (1.6.218; [temp.pre]/2, [basic.namespace.general]/1, [class.access.spec], [dcl.meaning.general]/1): each with its word, and what follows it
struct S { int a; static int s; static int u; int m(); }; namespace N { int v; }
int f1(int t) {
  template <class U> void h(U);
  int a = "a"; return 0; }
int f2(int t) {
  template <class U> void h(U) { }
  int a = "a"; return 0; }
int f3(int t) {
  template <class U> struct Q { int a = "b"; int b[-1]; };
  int a = "a"; return 0; }
int f4(int t) {
  template <> void h<int>(int);
  int a = "a"; return 0; }
int f5(int t) {
  template void h<int>(int);
  int a = "a"; return 0; }
int f6(int t) {
  if (t) {
    template <typename U,
      int K> U h(U *);
  }
  int a = "a"; return 0; }
int f7(int t) {
  namespace nn
  { int q; void g() { q = 1; } struct S { int a; }; }
  int a = "a"; return 0; }
int f8(int t) {
  inline namespace nn { int q; }
  namespace { int q; }
  namespace nn::mm { int q; }
  int a = "a"; return 0; }
int f9(int t) {
  public: int pp; t = 1;
  int a = "a"; return 0; }
int f10(int t) {
  if (t) private: t = 2;
  protected t = 2;
  int a = "a"; return 0; }
int f11(int t) {
  int S::x;
  int S::s = 1; int S::u;
  int S::*p;
  int a = "a"; return 0; }
int f12(int t) {
  int S::m() { return a; }
  int S::m();
  int S::m() const { return a; }
  int a = "a"; return 0; }
int f13(int t) {
  extern int N::v;
  int N::v = 2; int Unk::z;
  S S::t2; S x, S::s;
  if (t) { unsigned long S::s, k = 1; const char *S::p = 0; }
  int a = "a"; return 0; }
struct T { void m() {
  int S::s = 1; int a = "a"; } };
