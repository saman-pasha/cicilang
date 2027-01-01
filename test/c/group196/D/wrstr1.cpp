#define T "t"
typedef char *cp; typedef char ch;
struct S { char *m; const char *k; S(char *a = "d") : m("i"), k("k") { m = "j"; } char *g() { return "r"; } };
struct A { char *n; int i; char *a[2]; };
char *const g1 = "x";
cp g2 = "y", g3 = ("z");
char *g4[] = { "a", "b", 0 };
A g5 = { "n", 1, { "p", "q" } };
void h(cp, const char *);
void h2(char *const p, ...);
char *f(int c) {
  static char *s = "s";
  char *const a = "a";
  ch *b = "b"; cp d = T;
  wchar_t *w = L"w";
  char *e[2] = { "e",
    "f" };
  A l = { .n = "l" };
  h("h", "i"); h2("v", "w");
  b = "c";
  b = (char *)"c"; b = const_cast<char *>("d");
  S z; S t("t"); S *u = new S("u"); delete u;
  auto k = [](char *p) { return p; }; k("k");
  if (c) return "r";
  void *v = 0;
  char *n = new char[3]; delete[] n;
  char **pp = new char *("m"); delete pp;
  return "s" "t";
}
template <class X> struct V { X x; V() : x("v") { } void m() { x = "w"; } }; void z() { V<char *> v; v.m(); }
template <class X> X q(X x) { return "q"; } char *y = q<char *>("y");
