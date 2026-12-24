// an error of a declaration of several declarators that no one of them has alone, and the errors after it (1.6.209)
int g; double d; long arr[2];
auto *p = &g, *q = &d;
namespace n { auto *r = &g, *s = arr; int bad = nowhere; }
auto *u = &g, *v = nosuch;
auto *w = &g, *x = &g;
int main() {
  auto *y = &g, *z = &d;
  return *p + *n::r + *w + *y + also;
}
