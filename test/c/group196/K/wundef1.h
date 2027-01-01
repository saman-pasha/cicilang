static int h3(void);
static inline int h6(void);
static int h4(void) { return h3(); }
inline int h7(void); inline int h8(void);
int h5(void) { return h4() + h6() + h7(); }
