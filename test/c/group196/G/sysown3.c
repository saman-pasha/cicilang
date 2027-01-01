// FLAGS: --sysroot=root (a header that the root alone holds)
#include <rooth.h>
int main(void) { int a = 3; return leak(FWV) + *print(&a) - 8; }
