char16_t *a = u"a";
struct S { char16_t *u; unsigned char *c; };
void f(char32_t *);
int main() {
  char32_t *v = U"f";
  v = U"g";
  S s = { u"h", 0 };
  f(U"k");
  unsigned char *q = "a";
  signed char *r = "b"; void *w = "c";
  char *x = L"d"; wchar_t *y = "e";
}
