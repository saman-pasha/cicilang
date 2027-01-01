extern "C" int printf(const char *, ...);
struct A { int i; }; struct B1 { int i; }; struct V { int v; V() : v(7) {} virtual int f() { return 1; } }; struct W : B1, virtual V { int f() { return 2; } }; W ww; struct X : A, W { int g() { return 3; } }; X xx;
V *vs = &ww; V *va[] = {&ww, &xx}; W *wp = &xx; W *wa[2] = {&xx}; struct R { V *p; int k; } r = {&xx, 2}; const V *cv = &xx; void *vo = &xx; struct M { int z; W w; } mm; V *mv = &mm.w; W *mw = &mm.w; 
int main() { static V *sv = &ww; static V *sa[] = {&xx}; printf("%d %d %d %d %d %d\n", vs->v, va[0]->f(), va[1]->v, wp->f(), wa[0]->v, r.p->v); printf("%d %d %d %d %d %d\n", cv->v, vo == &xx, mv->v, mw->f(), sv->v, sa[0]->f()); }
