// a reference bound to a reference of static storage
#include <cstdio>
int o = 1; int &r1 = o; int &r5 = r1; int main() { printf("%d\n", r5); }
