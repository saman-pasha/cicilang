// clang's note of each error of the file scope (1.6.196): the declaration before it
int f1(void) { return 1; }
int f1(void) { return 2; }
int a1 = 1;
int a1 = 2;
struct S1 { int a; };
struct S1 { int a; };
int f2(int);
double f2(int);
extern int v1;
extern long v1;
typedef int t1;
typedef long t1;
enum { A1 };
enum { A1 };
int f3(void);
int f3;
struct S2 {
  int a;
  int a;
};
int f4(void);
static int f4(void) { return 1; }
struct S3 { int a; };
union S3 u3;
int main(void) { return 0; }
