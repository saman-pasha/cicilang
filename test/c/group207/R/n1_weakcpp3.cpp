int t1(void) { return 1; }
#pragma weak l1 = t1
int main(void) { return l1() - 1; }
