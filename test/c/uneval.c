#define SZW sizeof
#define ALW _Alignof
#define ALW2 __alignof__
int f(int); int a[4]; struct s { int m; } gs; volatile int vv;
void g(int i, int n)
{
    int v[n];
    long r;
    r = sizeof(i++);
    r = sizeof i--;
    r = sizeof(i = 1);
    r = sizeof(i += 1);
    r = sizeof(f(i));
    r = sizeof(f(i++));
    r = sizeof(v[i++]);
    r = sizeof(a[i++]);
    r = sizeof((void)i++, 1);
    r = sizeof(({ i++; }));
    r = sizeof(vv);
    r = sizeof(i ? i++ : 0);
    r = sizeof(-(i++));
    r = sizeof(gs.m++);
    r = sizeof((int)i++);
    r = sizeof(sizeof(i++));
    r = __alignof__(i++);
    r = _Alignof(i++);
    r = sizeof(__typeof__(i++));
    __typeof__(i++) t = 0;
    r = sizeof(int[i++]);
    r = sizeof(*(int (*)[n++])0);
    r = __builtin_constant_p(i++);
    r = sizeof(i++ ? 1 : 2);
    r = sizeof(i++), sizeof(i--);
    r = sizeof(
        i++);
    r = SZW(i++);
    r = SZW i++;
    r = ALW(i++);
    r = ALW2(i++);
    r = SZW(i) + SZW(n++);
    r = ALW(i);
    r = SZW(
        i--);
    (void)t;
}
