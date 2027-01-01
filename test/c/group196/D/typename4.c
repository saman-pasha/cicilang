// a pointer and an integer, a record and a number at each site, through typedefs (1.6.196)
typedef struct P { int x, y; } P_t; typedef int *ip; typedef int num;
int cnt; int arr[3]; ip gp;
int a(P_t q) { q->x = 1; return q->y; }
int b(void) { return &cnt; }
int c(void) { return gp; }
int d(void) { int *p = 0; return p; }
int e(void) { return arr; }
int f(void) { P_t v = { 1, 2 }; v = 3; v = gp; cnt = v; return v; }
num g(void) { int k = &cnt; k = &cnt; k = arr; k = "s"; return "s"; }
int *h(void) { int *p = cnt; p = 1.5; p = cnt; return cnt; }
P_t i(void) { P_t v = 3; return 3; }
void t(P_t v) { t(3); t(&v); t("s"); }
void u(num n) { u(&n); u(&cnt); u(gp); u(arr); }
int main(void) { return 0; }
