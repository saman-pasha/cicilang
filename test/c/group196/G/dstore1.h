#ifdef FOO
static inline int owz(void) { return FOO; }
#else
static inline int owz(void) { return 1; }
#endif
