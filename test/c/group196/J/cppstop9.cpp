// 1.6.214: C++'s own pieces at a stop, each error with the other items' after it
struct S1 {
  public int a;
  private int b;
};
int h1(S1 *s) { return s->a + z1; }
enum E1 { a1 = , c1 };
int h2() { return c1 + z2; }
int f1() {
  try { } catch { }
  return z3; }
int f2(double d) {
  return static_cast<int>d; }
int f3(double d) {
  return reinterpret_cast(d); }
struct S2 : { int a; };
struct S3 : public { int a; };
using namespace ;
using n1 = ;
int f4() {
  int *p = new;
  delete;
  return z4; }
int a2-b2;
int f5(int a) {
  if (a { return 1; }
  return z5; }
int f6(int a) {
  do { a--; } while a;
  return z6; }
struct S4 {
  int a, ;
  int b, c;
  int d:;
  int e[;
};
int h3(S4 *s) { return s->c + z7; }
namespace n2 int b3;
int h4() { return b3 + z8; }
template <class T, class U> struct E2;
template <class I> struct E2<T, I> { };
template <> struct E2<nosuch, int> { int a; };
template struct E2<int, nosuch>;
template <class T> int g1(T);
template <> int g1<nosuch>(int);
struct S5 { int a; };
int f7(S5 s) {
  if (S5) return z9;
  while (S5) return 1;
  return y1; }
static;
const;
int f8(int *p) {
  p[;
  return y2; }
