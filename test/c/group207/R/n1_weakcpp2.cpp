#pragma weak l1 = t1
extern "C" int l1(void);
extern "C" int t1(void) { return 1; }
int main(void) { return l1() - 1; }
