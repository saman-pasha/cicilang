extern int &rn;
struct C { static int &r; static int v; };
int &un = rn;
int &cn = C::r;
int *pn = &rn;
int a[2];
int n = 1;
int &rn = n;
int C::v = 6;
int &C::r = C::v;
int &dn = rn;
int main() { un = 3; cn += 2; *pn += 1; dn += 10; return n + C::v; }
