// a library's header under two roots over one home: <cerrno>'s read holds the root's errno.h, so its summary is kept by the root
#include <cerrno>
#ifdef EV_A
#warning the root is A
#endif
#ifdef EV_B
#warning the root is B
#endif
int main() { return errno - 3; }
