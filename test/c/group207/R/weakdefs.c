int a1(void) { return 4; }
int a2(void);
extern int o1;
extern int o2;
int t1(void) { return 3; }
int v1 = 3;
#pragma weak a1 = t1
#pragma weak a2 = t1
#pragma weak b1 = t1
#pragma weak b2 = t1
#pragma weak o1 = v1
#pragma weak o2 = v1
#pragma weak o3 = v1
#pragma weak o4 = v1
#pragma weak l1 = t2
#pragma weak l2 = t2
int a2(void);
int b1(void);
int b2(void) { return 5; }
extern int o1;
extern int o2;
extern int o2;
extern int o3;
int o3;
int o4 = 7;
int l1(void);
int t2(void);
int l2(void) { return 6; }
int t2(void) { return 2; }
int main(void) { int r = a2();
  r += l1();
  r += o1;
  r += o2;
  return r + o3 + b1(); }
