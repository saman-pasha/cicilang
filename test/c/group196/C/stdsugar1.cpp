#include <string>
#include <string_view>
struct P { const std::string cs; };
void h(const std::string &r, std::string v, P p, std::string *q, std::string_view sv, std::wstring w) {
  if (sv) {}
  std::string *q2 = &r;
  std::string a3[2]; int ig = a3;
  int *iw = &w;
  !v;
  const std::string *q3 = &w;
  switch (v) {}
  -v;
}
void g(std::string v, std::string *q) {
  v.foo();
  q->nope;
}
