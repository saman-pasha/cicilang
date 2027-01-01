// static data members of reference, pointer and array types defined out of their class (1.6.196)
extern int h0; int h0 = 3; double d0;
struct M1 { static int &a; static const int &b; static int &&c; static int *p; static int arr[2]; static int (*fp)(int); static int &e; };
int &M1::a = h0; const int &M1::b = h0; int &&M1::c = 3; int *M1::p = &h0; int M1::arr[2]; int (*M1::fp)(int) = nullptr;
double &M1::e = d0;
struct S { int v; }; int g0 = 3; S s0;
struct M { static int *p; static S *s; static const char *n[2]; static int **pp; static int (*fp)(int); static S arr[2][2]; static const int *const cp; static int *q; };
int *M::p = &g0; S *M::s = &s0; const char *M::n[2]; int **M::pp; int (*M::fp)(int) = nullptr; S M::arr[2][2]; const int *const M::cp = nullptr; const int *M::q;
int main() { return 0; }
