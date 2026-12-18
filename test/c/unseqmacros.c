#define INC(x) x++
#define BOTH(x) ((x)++ + (x)++)
#define SET(x, v) x = v
#define TWICE(e) e + e
#define ASSIGN i = i++
#define SZ(x) sizeof(x)
#define ID(x) x
#define ID2(x) ID(x)
#define SZI sizeof(i++)
#define SZ2(x) sizeof x
#define ARG(x) (x)
#define PLUS(a, b) a + b
#define ALN(x) __alignof__(x)
#define WRAP(s) s
int f(int);
void g(int i, int j)
{
    i = INC(i);
    j = BOTH(i);
    SET(i, i++);
    j = TWICE(i++);
    ASSIGN;
    j = SZ(i++);
    j = INC(i) + i;
    j = i + INC(i);
    j = ID(i++ + i++);
    j = ID(i++) + ID(i++);
    j = ID2(i++ + i);
    j = SZ(i++);
    j = SZI;
    j = SZ2(i++);
    j = sizeof(ID(i++));
    j = sizeof ARG(i++);
    j = PLUS(i++, i);
    j = PLUS(i, i++);
    j = ALN(i++);
    WRAP(j = i++ + i++;)
    WRAP(j = sizeof(i++);)
    j = ID(i) + i++;
    j = ID(i + i++);
    j = ID(i++ + i);
    j = ID(i) + ID(i++);
    j = ID(i++) + ID(i);
}
