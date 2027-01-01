struct R { int q; }; typedef int *Q; typedef struct R *Rp; void fn(void);
void f(int *p, Q q, struct R *r, Rp rp, int **pp, struct R **rr, void *v, int a[3], struct R ra[2]) { p.z; q.z; r.z; rp.z; pp.z; rr.z; v.z; a.z; ra.z; r->z; p->z; q->z; pp->z; fn.z; fn->z; v->z; }
