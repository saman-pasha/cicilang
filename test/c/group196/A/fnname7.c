const char *s = __func__;
static const char *const t[] = { __FUNCTION__, __PRETTY_FUNCTION__ };
int n = sizeof(__func__);
int f(int a[sizeof __func__]);
int g(int a[sizeof __func__]) { return a[0]; }
enum { E = sizeof __func__ };
struct { const char *s; int k; } r = { __func__,
   sizeof __func__ };
int h(void) { extern int zz[sizeof __func__]; struct q { int a[sizeof __func__]; }; return sizeof(struct q); }
