struct __attribute__((unavailable("use New"))) Old { int a; };
enum { OLD_A __attribute__((unavailable)), OLD_B };
typedef int oldt __attribute__((unavailable("gone")));
inline int hdruse() { return OLD_B; }
