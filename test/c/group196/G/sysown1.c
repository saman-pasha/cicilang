// FLAGS: -isystem sys
#include <sysh.h>
int main(void) { int a = 3; return leak(FWV) + *print(&a) - 8; }
