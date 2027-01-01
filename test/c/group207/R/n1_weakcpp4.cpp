#pragma weak l1
extern "C" int l1(void);
int l2(void);
#pragma weak l2
#pragma weak l3
int l3(void);
int main(void) { if (l1) return 1; if (l2) return 2; return 0; }
