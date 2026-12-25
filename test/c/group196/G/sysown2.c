// FLAGS: -iframework fw ; the framework's header is the system's: its functions are not checked
#include <Zed/Zed.h>
int main(void) { int a = 3; return leak(FWV) + *print(&a) - 8; }
