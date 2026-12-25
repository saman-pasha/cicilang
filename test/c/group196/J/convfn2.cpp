#include <memory>
#include <string>
struct B { int b = 1; }; struct D : B { int d = 2; };
struct P { D x; operator D *() { static D s; s = x; return &s; } }; struct Q { const char *s; operator const char *() const { return s; } }; struct R { int v[2]; operator int *() { return v; } operator const int *() const { return v; } }; struct V { int *p; operator void *() const { return p; } }; typedef int (*FP)(int); struct F { static int g(int a) { return a; } operator FP() { return g; } };
int main() { P p; B *b = p; D *d = p; int nn = 0; { P pq; void *v2 = pq; nn = v2 != nullptr; } void *v = b; const D *cd = d; Q q{"ab"}; const char *s = q; const void *cv = q; std::string str(q); R r{{1, 2}}; int *i = r; const int *ci = r; const R cr{{3, 4}}; const int *cc = cr; int z; V vv{&z}; void *vp = vv; if (q) z = 1; int k = i[1]; bool t = p; int **pp = &i; F fo; FP fp = fo; k += fo(1) + fp(1) - 2;
  return b->b + d->d + cd->d + (v != nullptr) + (cv != nullptr) + (int)str.size() + ci[0] + cc[1] + (vp != nullptr) + k + t + **pp + q[1] - 'b' == 19 ? 0 : 1; }
