struct P { int a; };
struct C { static int n; static int &rn; static const int &cr; static int *p; static const char *s[2]; static int (&ar)[2]; static P &q; static int (&f)(int); static int &&rr; static int *&pr; };
int C::n = 11; int arr[2]; P gp; int ff(int x) { return x; }
int &C::rn = C::n;
const int &C::cr = 4;
int *C::p = &C::n;
const char *C::s[2] = {"a", "b"};
int (&C::ar)[2] = arr;
P &C::q = gp;
int (&C::f)(int) = ff;
int &&C::rr = 5;
int *&C::pr = C::p;
int main() { C::rn = 4; return C::n + C::cr + *C::p + C::ar[1] + C::q.a + C::f(2) + C::rr + *C::pr + (C::s[1][0] == 'b'); }
