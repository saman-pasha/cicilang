struct __attribute__((packed)) P { char c; int i; short s[2]; struct { long l; } in; char d; };
struct Q { char c; int i; } __attribute__((packed));
#pragma pack(push, 1)
struct R { char c; int i; };
#pragma pack(pop)
struct O { char k; struct P p; } o; struct W { int i; char c; } __attribute__((packed)); struct __attribute__((packed, aligned(4))) X { int i; char c; int j; };
typedef struct __attribute__((packed)) { char c; int i; } T;
void vi(int *); void vv(void *); void vc(char *); void vcp(const int *);
int f(struct P *pp, struct Q q, struct R r, struct W w, struct X x, T t, struct P arr[2]) {
  int *a = &pp->i; int *b = &q.i; int *c = &r.i; int *d = &w.i; int *e = &x.i; int *g = &x.j; int *h = &t.i;
  vv(&pp->i); vc((char *)&pp->i); vi((int *)&pp->i); vcp(&pp->i); vi(&(pp->i)); vi(&o.p.i); short *s = pp->s; long *l = &pp->in.l; char *cc = &pp->d; int *m = &arr[1].i;
  a = &pp->i; void *v = &pp->i; long sum = (long)&pp->i; if (&pp->i == a) return 1; short *s2 = &pp->s[1];
  return *&pp->i; }
int main(void) { return 0; }
