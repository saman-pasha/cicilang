#define INC(x) x++
#define SZ(x) sizeof(x)
#define ID(x) x
#define PLUS ++
int g(int i) {
  int a = sizeof(INC(i));
  a += SZ(i++);
  a += sizeof(ID(i)++);
  a += sizeof(i PLUS);
  a += sizeof(ID(i++));
  a += sizeof(ID(i) = 2);
  a += sizeof(1 + INC(i));
  a += SZ(ID(i++));
  return a;
}
