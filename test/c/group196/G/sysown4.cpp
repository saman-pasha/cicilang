// FLAGS: -isystem sysg ; C++'s functions of a system directory's header are not checked either
#include <syshpp.h>
int main() { int a = 3; return leakpp(FWP) + *printpp(&a) - 8; }
