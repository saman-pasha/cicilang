extern "C" int printf(const char *, ...); extern "C" unsigned long strlen(const char *);
// a string literal for a pointer to its own characters is taken, the wide ones too
struct S { wchar_t *w; const char16_t *u; char *c; };
int f(wchar_t *w, wchar_t *v = L"xy") { int n = 0; while (w[n]) ++n; return n * 10 + (v[1] == L'y'); }
int main() {
  wchar_t *w = L"abc"; const char16_t *u = u"de"; w = L"abcd";
  S s = { L"g", u"h", "ij" }; S *p = new S{ L"k", u"l", "mn" };
  printf("%d %d %d %lu\n", f(w), f(L"ab"), (int)u[1], strlen(s.c) + strlen(p->c)); delete p;
  return s.w[0] == L'g' && s.u[0] == u'h' ? 0 : 1;
}
